const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const { onSchedule } = require('firebase-functions/v2/scheduler');
const admin = require('firebase-admin');

admin.initializeApp();
const db = admin.firestore();
const messaging = admin.messaging();

function todayDateKeyIst() {
  const now = new Date();
  const ist = new Date(now.getTime() + 5.5 * 60 * 60 * 1000);
  return ist.toISOString().slice(0, 10);
}

async function sendToTokens(tokens, notification, data = {}) {
  const unique = [...new Set(tokens.filter(Boolean))];
  if (unique.length === 0) return;

  for (let i = 0; i < unique.length; i += 500) {
    const chunk = unique.slice(i, i + 500);
    await messaging.sendEachForMulticast({
      tokens: chunk,
      notification,
      data,
    });
  }
}

/**
 * 1. Sends FCM push when an admin creates an announcement.
 */
exports.onAnnouncementCreated = onDocumentCreated(
  'announcements/{announcementId}',
  async (event) => {
    const snap = event.data;
    if (!snap) return;
    const data = snap.data();
    const centreId = data.centreId;
    if (!centreId) return;

    const usersSnap = await db
      .collection('users')
      .where('centreId', '==', centreId)
      .where('active', '==', true)
      .get();

    const tokens = [];
    for (const doc of usersSnap.docs) {
      const user = doc.data();
      if (data.audience === 'team' && user.teamId !== data.teamId) continue;
      if (
        data.audience === 'selected' &&
        !(data.targetUids || []).includes(doc.id)
      ) {
        continue;
      }
      if (Array.isArray(user.fcmTokens)) {
        tokens.push(...user.fcmTokens);
      }
    }

    await sendToTokens(
      tokens,
      {
        title: data.title || 'Announcement',
        body: data.message || '',
      },
      { route: 'inbox', announcementId: snap.id }
    );
  }
);

/**
 * 2. Evening reminder (20:00 Asia/Kolkata) to devotees with no entry today.
 */
exports.eveningDevoteeReminder = onSchedule(
  {
    schedule: '0 20 * * *',
    timeZone: 'Asia/Kolkata',
  },
  async () => {
    const dateKey = todayDateKeyIst();
    const centresSnap = await db.collection('centres').get();

    for (const centreDoc of centresSnap.docs) {
      const centre = centreDoc.data();
      if (centre.eveningReminderEnabled === false) continue;

      const centreId = centreDoc.id;
      const [usersSnap, entriesSnap] = await Promise.all([
        db
          .collection('users')
          .where('centreId', '==', centreId)
          .where('active', '==', true)
          .get(),
        db
          .collection('entries')
          .where('centreId', '==', centreId)
          .where('dateKey', '==', dateKey)
          .where('status', '==', 'valid')
          .get(),
      ]);

      const loggedUids = new Set(entriesSnap.docs.map((d) => d.data().devoteeId));
      const tokens = [];
      for (const uDoc of usersSnap.docs) {
        const u = uDoc.data();
        if (u.role !== 'devotee' && u.role !== 'teamLeader') continue;
        if (loggedUids.has(uDoc.id)) continue;
        if (Array.isArray(u.fcmTokens)) {
          tokens.push(...u.fcmTokens);
        }
      }

      await sendToTokens(
        tokens,
        {
          title: centre.name || 'Book Distribution',
          body: 'Aaj ki seva ki entry bhool na jaayein 🙏',
        },
        { route: 'home' }
      );
    }
  }
);

/**
 * 3. Morning reminder (08:00 Asia/Kolkata) to admins to share yesterday's report.
 */
exports.morningAdminReportReminder = onSchedule(
  {
    schedule: '0 8 * * *',
    timeZone: 'Asia/Kolkata',
  },
  async () => {
    const centresSnap = await db.collection('centres').get();

    for (const centreDoc of centresSnap.docs) {
      const centre = centreDoc.data();
      if (centre.morningReminderEnabled === false) continue;

      const adminsSnap = await db
        .collection('users')
        .where('centreId', '==', centreDoc.id)
        .where('role', '==', 'admin')
        .where('active', '==', true)
        .get();

      const tokens = [];
      for (const aDoc of adminsSnap.docs) {
        const u = aDoc.data();
        if (Array.isArray(u.fcmTokens)) {
          tokens.push(...u.fcmTokens);
        }
      }

      await sendToTokens(
        tokens,
        {
          title: centre.name || 'Book Distribution',
          body: 'Kal ki report taiyar hai',
        },
        { route: 'reports' }
      );
    }
  }
);


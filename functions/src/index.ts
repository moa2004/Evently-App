import * as admin from 'firebase-admin';
import * as functions from 'firebase-functions';

admin.initializeApp();

export const onAuthUserCreate = functions.auth.user().onCreate(async (user) => {
  const userDoc = admin.firestore().collection('users').doc(user.uid);
  const snapshot = await userDoc.get();
  if (!snapshot.exists) {
    await userDoc.set({
      name: user.displayName ?? 'Evently User',
      email: user.email ?? '',
      avatarUrl: user.photoURL ?? '',
      favoriteEventIds: [],
      languageCode: 'en',
      themeMode: 'light',
      fcmTokens: [],
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  }
});

export const onAuthUserDelete = functions.auth.user().onDelete(async (user) => {
  await admin.firestore().collection('users').doc(user.uid).delete();
});

export const onEventCreated = functions.firestore
  .document('events/{eventId}')
  .onCreate(async (snapshot, context) => {
    const event = snapshot.data();
    if (!event) {
      return;
    }

    const title = event.title ?? 'New Event';
    const description = event.description as string | undefined;

    await admin.messaging().send({
      topic: 'events-updates',
      notification: {
        title,
        body: description != null && description.length > 80
          ? `${description.substring(0, 80)}...`
          : (description ?? 'Tap to explore the details'),
      },
      data: {
        eventId: context.params.eventId,
        title,
      },
    });
  });

export const onFavoritesUpdated = functions.firestore
  .document('users/{userId}')
  .onUpdate(async (change) => {
    const beforeFavorites = (change.before.get('favoriteEventIds') as string[] | undefined) ?? [];
    const afterFavorites = (change.after.get('favoriteEventIds') as string[] | undefined) ?? [];

    if (afterFavorites.length <= beforeFavorites.length) {
      return;
    }

    const newlyAdded = afterFavorites.filter((id) => !beforeFavorites.includes(id));
    if (newlyAdded.length == 0) {
      return;
    }

    await admin
      .firestore()
      .collection('events')
      .doc(newlyAdded[0])
      .update({ favoritesCount: admin.firestore.FieldValue.increment(1) });
  });

export const sendDirectNotification = functions.https.onCall(async (data, context) => {
  if (!context.auth?.uid) {
    throw new functions.https.HttpsError('unauthenticated', 'Authentication required.');
  }

  const targetUid = data.targetUid as string | undefined;
  const title = data.title as string | undefined;
  const body = data.body as string | undefined;
  const payload = (data.data ?? {}) as Record<string, string>;

  if (!targetUid || !title || !body) {
    throw new functions.https.HttpsError('invalid-argument', 'Missing notification data.');
  }

  const targetDoc = await admin.firestore().collection('users').doc(targetUid).get();
  if (!targetDoc.exists) {
    throw new functions.https.HttpsError('not-found', 'Target user not found.');
  }

  const tokens = (targetDoc.get('fcmTokens') as string[] | undefined) ?? [];
  if (tokens.length === 0) {
    return { success: false, reason: 'no-tokens' };
  }

  const response = await admin.messaging().sendEachForMulticast({
    tokens,
    notification: { title, body },
    data: payload,
  });

  return { success: true, response };
});


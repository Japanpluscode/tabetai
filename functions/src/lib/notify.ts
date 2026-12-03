import { Firestore, Timestamp } from 'firebase-admin/firestore';

export type NotifType = 'N1' | 'N2' | 'N3' | 'N4' | 'N5' | 'N6' | 'N7' | 'N8' | 'N9' | 'N10' | 'N11' | 'N12' | 'N15' | 'N16' | 'N18' | 'N19' | 'N17' | 'R1' | 'R2' | 'R3' | 'R4' | 'R5' | 'R6';
type Lang = 'en' | 'ja';
type Params = Record<string, string | number>;

const T: Record<NotifType, { channel: string; en: [string, string]; ja: [string, string] }> = {
  N1: { channel: 'visits', en: ['Discount applied', 'You saved ¥{saved} at {restaurant}.'], ja: ['割引を適用しました', '{restaurant}で¥{saved}お得になりました。'] },
  N2: { channel: 'coupons', en: ['Stamp collected', '{n} of 4 stamps at {restaurant}.'], ja: ['スタンプを獲得', '{restaurant}のスタンプ {n}/4。'] },
  N3: { channel: 'coupons', en: ['Coupon unlocked!', '25% off at {restaurant}, valid until {date}.'], ja: ['クーポンを獲得！', '{restaurant}で25%オフ。{date}まで有効。'] },
  N4: { channel: 'coupons', en: ['Coupon ending soon', 'Your 25% coupon at {restaurant} ends on {date}.'], ja: ['クーポンの期限が近づいています', '{restaurant}の25%クーポンは{date}までです。'] },
  N5: { channel: 'coupons', en: ['Coupon expired', 'Your coupon at {restaurant} has expired.'], ja: ['クーポンの期限が切れました', '{restaurant}のクーポンは期限切れです。'] },
  N6: { channel: 'coupons', en: ['Stamps reset soon', 'You have {n} stamps at {restaurant}. Stamps reset on the 1st.'], ja: ['まもなくスタンプがリセット', '{restaurant}のスタンプは{n}個。1日にリセットされます。'] },
  N7: { channel: 'reminders', en: ['How was {restaurant}?', 'Rate your visit. You have {days} days left.'], ja: ['{restaurant}はいかがでしたか？', '来店を評価してください。残り{days}日です。'] },
  N8: { channel: 'reminders', en: ['Last chance to rate', 'Rating for {restaurant} closes on {date}.'], ja: ['評価は今がラストチャンス', '{restaurant}の評価は{date}に締め切られます。'] },
  N9: { channel: 'visits', en: ['Bill amount updated', '{restaurant} changed your bill to ¥{amount}.{reasonText}'], ja: ['会計金額が更新されました', '{restaurant}がお会計を¥{amount}に変更しました。{reasonText}'] },
  N11: { channel: 'reminders', en: ['Discount day today', '{restaurant} gives {percent}% off today.'], ja: ['今日は割引日です', '{restaurant}は本日{percent}%オフです。'] },
  N15: { channel: 'account', en: ['Payment problem', 'Update your payment method to keep using Tabetai.'], ja: ['お支払いに問題があります', '引き続きご利用いただくには、お支払い方法を更新してください。'] },
  N16: { channel: 'account', en: ['Subscription ended', 'Subscribe to keep your discounts.'], ja: ['定期購読が終了しました', '割引を続けるには再度ご登録ください。'] },
  R3: { channel: 'reviews', en: ['New rating', 'New {stars}-star rating'], ja: ['新しい評価', '{stars}つ星の評価が届きました'] },
  R5: { channel: 'reminders', en: ['Discount changes tomorrow', 'Your new discount starts tomorrow.'], ja: ['割引が明日変わります', '新しい割引が明日から始まります。'] },
  R6: { channel: 'visits', en: ['A customer reported a problem', 'Check your transactions.'], ja: ['お客様から報告があります', '取引をご確認ください。'] },
  N10: { channel: 'visits', en: ['Visit cancelled', '{restaurant} cancelled your visit. Reason: {reason}.'], ja: ['来店が取り消されました', '{restaurant}が来店を取り消しました。理由: {reason}'] },
  N12: { channel: 'reminders', en: ['Discount changing', '{restaurant} will give {percent}% on {days} from {date}.'], ja: ['割引が変更されます', '{restaurant}は{date}から{days}に{percent}%割引になります。'] },
  N17: { channel: 'account', en: ['Report update', 'We replied to report #{ref}.'], ja: ['報告の更新', '報告 #{ref} に返信しました。'] },
  R4: { channel: 'account', en: ['Restaurant review result', '{result}'], ja: ['店舗審査の結果', '{result}'] },
  N18: { channel: 'account', en: ['Scanning paused', 'Scanning is paused until {date}.'], ja: ['スキャンを一時停止中', '{date}までスキャンできません。'] },
  N19: { channel: 'account', en: ['Welcome to Tabetai', 'Eat more, pay less. Find a restaurant near you.'], ja: ['Tabetaiへようこそ', 'たくさん食べて、おトクに。近くのお店を探しましょう。'] },
  R1: { channel: 'visits', en: ['New customer visit', 'New visit ¥{amount}'], ja: ['新しい来店', '新しい来店 ¥{amount}'] },
  R2: { channel: 'receipts', en: ['Check this bill', 'A bill was flagged for review.'], ja: ['会計を確認してください', '要確認の会計があります。'] },
};

const fill = (s: string, p: Params) => s.replace(/\{(\w+)\}/g, (_, k) => String(p[k] ?? ''));

export function render(type: NotifType, lang: Lang, params: Params) {
  const t = T[type];
  const [title, body] = t[lang];
  return { title: fill(title, params), body: fill(body, params), channel: t.channel };
}

/** Sends a push to a user's devices. Injected so tests never touch FCM. */
export interface Pusher {
  send(uid: string, msg: { title: string; body: string; link: string; channel: string; lang: Lang }): Promise<void>;
}
export const noPush: Pusher = { async send() {} };

/** Writes the in-app notification and (when `push`) sends the push, in the user's language. */
export async function notify(
  db: Firestore, pusher: Pusher, uid: string, type: NotifType, params: Params, link: string, now: Date, push = true,
): Promise<void> {
  const user = await db.doc(`users/${uid}`).get();
  const lang: Lang = user.get('lang') === 'ja' ? 'ja' : 'en';
  const m = render(type, lang, params);
  await db.collection(`users/${uid}/notifications`).add({
    type, title: m.title, body: m.body, titleKey: type, params, link, read: false, createdAt: Timestamp.fromDate(now),
  });
  // Push only when the user's toggle for this kind is on. In-app is always written; "account" cannot be turned off.
  const prefs = (user.get('notifPrefs') ?? {}) as Record<string, unknown>;
  const allowed = m.channel === 'account' || prefs[m.channel] !== false;
  if (push && allowed) await pusher.send(uid, { ...m, link, lang }).catch(() => {});
}

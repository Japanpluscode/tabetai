"""Append new strings to both ARB files. Usage: python3 tools/add_strings.py"""
import json, collections
S = collections.OrderedDict()
def add(k, en, ja, ph=None): S[k] = (en, ja, ph)

# account deletion
add('deleteWarn', 'Your account and personal data will be removed. This cannot be undone.', 'アカウントと個人データが削除されます。この操作は元に戻せません。')
add('deleteSubNote', 'Deleting your account does not cancel your store subscription. Manage it in your App Store or Google Play settings.', 'アカウントを削除しても、ストアの定期購読は解約されません。App StoreまたはGoogle Playの設定で管理してください。')
add('deleteSendCode', 'Send SMS code', 'SMSコードを送信')
add('deleteEnterCode', 'Enter the 6-digit code we sent to confirm.', '確認のため、送信された6桁のコードを入力してください。')
add('deleteConfirmBtn', 'Delete my account', 'アカウントを削除する')
# profile edit / avatar
add('avatarTitle', 'Choose an avatar', 'アバターを選択')
add('profileSaved', 'Saved', '保存しました')
add('nameRequired', 'Name is required', '名前を入力してください')
add('emailInvalid', 'Enter a valid email', '有効なメールアドレスを入力してください')
add('phoneReadOnly', 'Phone number cannot be changed', '電話番号は変更できません')
# legal / faq
add('legalPending', 'This text will be published before launch.', 'この文書は公開前に掲載されます。')
for i, (q, a, qj, aj) in enumerate([
  ('How does the discount work?', 'Each restaurant gives a fixed discount on 2 days of the week. Scan the restaurant QR, photograph your bill and show the result to the cashier.', '割引はどう使いますか？', '各店舗は週2日、決まった割引を提供します。お店のQRをスキャンし、お会計を撮影して、結果をレジでお見せください。'),
  ('What is the minimum purchase?', 'Each restaurant sets a minimum of ¥500 or ¥1,000. Below it there is no discount and no stamp, and you can try again the same day.', '最低利用額とは？', '各店舗が500円または1,000円の最低利用額を設定します。未満の場合、割引とスタンプはなく、同じ日にやり直せます。'),
  ('How do stamps and coupons work?', 'You get 1 stamp per discount visit. 4 stamps at one restaurant in a month give you a 25% coupon valid for 30 days.', 'スタンプとクーポンは？', '割引利用1回につきスタンプ1個。同じ店舗で1か月に4個集めると、30日間有効の25%クーポンがもらえます。'),
  ('Can I use a photo from my gallery?', 'No. The bill must be photographed live with the camera.', 'ギャラリーの写真は使えますか？', 'いいえ。お会計はカメラでその場で撮影してください。'),
  ('Why can I not scan?', 'You must be within 100 m of the restaurant, on one of its discount days, while it is open.', 'スキャンできないのはなぜ？', 'お店から100m以内で、割引日かつ営業中である必要があります。'),
  ('How do I rate a visit?', 'Open the receipt and tap Rate within 14 days.', '訪問を評価するには？', '14日以内にレシートを開いて「評価する」をタップしてください。'),
], 1):
    add(f'faqQ{i}', q, qj); add(f'faqA{i}', a, aj)
# owner
for k, en, ja in [
 ('ownerTitle','Restaurant','レストラン'),('ownerOverview','Overview','概要'),('ownerMenu','Menu','メニュー'),
 ('ownerDiscount','Discount','割引'),('ownerTx','Transactions','取引'),('ownerReviews','Reviews','レビュー'),
 ('visitsToday','Visits today','本日の来店'),('discountGiven','Discount given','割引総額'),('flaggedLabel','Flagged','要確認'),
 ('visitsLatest','Visits (latest 200)','来店(直近200件)'),('showQr','Show QR','QRを表示'),
 ('qrTitle','Restaurant QR','店舗QR'),('qrHint','This QR changes every minute. Keep this screen open for customers.','このQRは1分ごとに更新されます。お客様のためにこの画面を開いたままにしてください。'),
 ('addDish','Add dish','料理を追加'),('editDish','Edit dish','料理を編集'),('dishName','Dish name','料理名'),('dishPrice','Price (¥)','価格(円)'),
 ('dishHidden','Hidden','非表示'),('dishLimitTitle','Free plan limit reached','無料プランの上限です'),
 ('dishLimitBody','The free plan allows up to 6 dishes. Upgrade to Premium for unlimited dishes.','無料プランでは料理は6品までです。プレミアムで無制限になります。'),
 ('discountDaysLabel','Discount days (choose exactly 2)','割引日(2日を選択)'),('percentLabel','Discount percentage','割引率'),
 ('scheduleChange','Schedule change','変更を予約'),('pendingChangeLabel','Pending change','予約中の変更'),
 ('changeRule','A change is allowed once every 2 months and starts on the 1st of a month.','変更は2か月に1回で、毎月1日に反映されます。'),
 ('editAmount','Edit amount','金額を修正'),('cancelVisit','Cancel visit','来店を取消'),('newAmount','Correct bill total (¥)','正しい会計額(円)'),
 ('reasonLabel','Reason (required)','理由(必須)'),('actionDone','Done. The customer was notified.','完了しました。お客様に通知しました。'),
 ('noItems','Nothing here yet','まだありません'),('ownerNoRestaurant','No restaurant found for this account.','このアカウントの店舗が見つかりません。'),
 ('forceUpdateTitle','Update required','アップデートが必要です'),('forceUpdateBody','Please update Tabetai to keep using it.','引き続きご利用いただくにはアップデートしてください。'),
 ('forceUpdateBtn','Open store','ストアを開く'),('offlineBanner',"You're offline",'オフラインです'),
]:
    add(k, en, ja)
add('changeScheduled', 'Change scheduled. It starts on {date}.', '変更を予約しました。{date}に反映されます。', {'date': 'String'})
add('minPurchaseLabel', 'Minimum purchase (¥500 or ¥1,000)', '最低利用額(500円または1,000円)')
add('errChangeTooSoon', 'You can change the discount again on {date}.', '割引は{date}以降に再度変更できます。', {'date': 'String'})
add('addedDishFirst', 'Add your first dish', '最初の料理を追加')
add('moreActions', 'More', 'その他')
for k, en, ja in [
 ('errDailyLimit','You reached the limit of 3 discounts today.','本日の割引利用は3回までです。'),
 ('errRateLimited','Too many attempts. Please try again later.','試行回数が多すぎます。しばらくしてからお試しください。'),
 ('errVisitOpen','You already have a visit in progress. Finish or cancel it first.','進行中の来店があります。完了またはキャンセルしてください。'),
 ('errSelfScan','Restaurant owners cannot use discounts at their own restaurant.','店舗オーナーは自店で割引を利用できません。'),
 ('errVisitExpired','This visit has expired. Please scan again.','この来店は期限切れです。もう一度スキャンしてください。'),
 ('errBillInvalid','We could not accept this photo. Please take a new photo of your bill.','この写真は使用できません。お会計をもう一度撮影してください。'),
 ('errBillUnreadable','We could not read the bill. Please retake the photo.','お会計を読み取れませんでした。撮り直してください。'),
 ('errAmountInvalid','Enter a valid bill amount (¥300 or more).','有効な金額を入力してください(300円以上)。'),
 ('errCouponInvalid','This coupon cannot be used here.','このクーポンは利用できません。'),
]:
    add(k, en, ja)
for k, en, ja in [
 ('errRatingClosed','The rating period (14 days) has ended.','評価期間(14日間)が終了しました。'),
 ('errAlreadyRated','You already rated this visit.','この来店はすでに評価済みです。'),
 ('errReauth','Please confirm your phone number again.','もう一度電話番号を確認してください。'),
]:
    add(k, en, ja)
add('statusLabel', 'Status', '状態')

for lang, idx in (('en', 0), ('ja', 1)):
    p = f'lib/l10n/app_{lang}.arb'
    d = json.load(open(p), object_pairs_hook=collections.OrderedDict)
    for k, v in S.items():
        if k in d: continue
        d[k] = v[idx]
        if v[2] and lang == 'en':
            d['@' + k] = {'placeholders': {n: {'type': t} for n, t in v[2].items()}}
        elif v[2]:
            d['@' + k] = {'placeholders': {n: {'type': t} for n, t in v[2].items()}}
    json.dump(d, open(p, 'w'), ensure_ascii=False, indent=2); open(p, 'a').write('\n')
print(len(S), 'strings')

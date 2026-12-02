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

# ---- restaurant side (onboarding, profile, staff, plan)
for k, en, ja in [
 ('ownerStart','I own a restaurant','レストランを運営しています'),
 ('regTitle','Register your restaurant','レストランを登録'),
 ('regIntro','Fill in the form. We review every restaurant before it appears in the app.','フォームに入力してください。掲載前に審査を行います。'),
 ('secInfo','Restaurant info','店舗情報'),('secLocation','Location','場所'),('secHours','Opening hours','営業時間'),
 ('secDiscount','Discount','割引'),('secPhotos','Photos','写真'),('secLicense','Business license','営業許可証'),
 ('nameJaLabel','Name (Japanese)','店名(日本語)'),('nameEnLabel','Name (English, optional)','店名(英語・任意)'),
 ('categoryLabel','Category','カテゴリ'),('addressLabel','Address','住所'),('phoneShopLabel','Restaurant phone (optional)','店舗電話番号(任意)'),
 ('useMyLocation','Use my current location (be at the restaurant)','現在地を使用(店舗で操作してください)'),
 ('locationSet','Location saved','位置を保存しました'),('locationNeeded','Set the location first','先に位置を設定してください'),
 ('radiusLabel','Scan radius (m)','スキャン範囲(m)'),('closedDay','Closed','定休日'),('opensAt','Opens','開店'),('closesAt','Closes','閉店'),
 ('twoDaysNeeded','Choose exactly 2 discount days','割引日を2日選択してください'),
 ('addPhoto','Add photo','写真を追加'),('coverPhoto','The first photo is the cover (up to 6)','最初の写真がカバーになります(最大6枚)'),
 ('licenseHint','Upload a photo of your business license. It is only seen by our team.','営業許可証の写真をアップロードしてください。スタッフのみが確認します。'),
 ('licenseNeeded','Add the license photo','許可証の写真を追加してください'),('licenseAdded','License photo added','許可証の写真を追加しました'),
 ('submitApplication','Submit for review','審査に申し込む'),('applicationSent','Application sent. We will tell you when it is reviewed.','申し込みを送信しました。審査結果をお知らせします。'),
 ('statusPending','Under review. Your restaurant is hidden until it is approved.','審査中です。承認されるまで表示されません。'),
 ('statusRejected','Needs changes','修正が必要です'),('statusPaused','Discounts are paused','割引を一時停止中です'),
 ('statusSuspended','Your restaurant is suspended. Contact support.','店舗は停止されています。サポートにご連絡ください。'),
 ('pauseDiscounts','Pause discounts','割引を一時停止'),('pauseHint','While paused, customers cannot scan (shown as closed).','一時停止中はスキャンできません(閉店扱い)。'),
 ('restProfile','Restaurant profile','店舗プロフィール'),('staffTitle','Staff & access','スタッフとアクセス'),
 ('planTitle','Plan & billing','プランとお支払い'),('menuMore','Restaurant menu','店舗メニュー'),
 ('inviteStaff','Invite staff','スタッフを招待'),('staffPhone','Phone number (+81...)','電話番号(+81...)'),
 ('roleManager','Manager (edit and cancel transactions, menu)','マネージャー(取引の修正・取消、メニュー)'),('roleStaff','Staff (view only)','スタッフ(閲覧のみ)'),
 ('staffAdded','Staff added','スタッフを追加しました'),('staffInvited','Invite saved. It starts when they sign up.','招待を保存しました。登録後に有効になります。'),
 ('staffRemove','Remove','削除'),('staffNone','No staff yet (max 5)','スタッフはまだいません(最大5名)'),('staffLimit','You reached 5 staff.','スタッフは5名までです。'),
 ('planFree','Free','無料'),('planPremium','Premium','プレミアム'),('planCurrent','Your plan','現在のプラン'),
 ('planFreeBody','Up to 6 dishes. No commission.','料理6品まで。手数料なし。'),
 ('planPremiumBody','Unlimited dishes and extra analytics. Price to be announced.','料理数無制限と分析機能。価格は後日発表。'),
 ('planSoon','Premium is coming soon','プレミアムは近日公開'),
 ('replyReview','Reply','返信'),('replyHint','Your reply (max 200 characters, once)','返信(200文字まで・1回のみ)'),
 ('yourReply','Your reply','あなたの返信'),('reportReview','Report','報告'),('reportReviewHint','Why is this review abusive?','このレビューが不適切な理由'),
 ('reportReviewSent','Report sent to our team.','報告を送信しました。'),
 ('errStaffLimit','You reached the limit of 5 staff.','スタッフは5名までです。'),('errAlreadyReplied','You already replied to this review.','このレビューにはすでに返信済みです。'),
 ('errAlreadyRegistered','This is already registered.','すでに登録されています。'),
 ('catSushi','Sushi','寿司'),('catRamen','Ramen','ラーメン'),('catIzakaya','Izakaya','居酒屋'),('catCafe','Cafe','カフェ'),
 ('catYakiniku','Yakiniku','焼肉'),('catNoodles','Udon / Soba','うどん・そば'),('catOther','Other','その他'),
]:
    add(k, en, ja)

# ---- sign up without phone, verify phone after payment
for k, en, ja in [
 ('haveAccount','I already have an account','すでにアカウントをお持ちの方'),
 ('signInTitle','Sign in','ログイン'),
 ('signInBody','Use the phone number of your account.','アカウントの電話番号を入力してください。'),
 ('verifyPhoneTitle','Verify your phone','電話番号を確認'),
 ('verifyPhoneBody','Thank you! Please verify your phone number to start using your discounts. One phone number can only be used for one account.','ありがとうございます！割引を使うために電話番号を確認してください。1つの電話番号につき1つのアカウントのみ利用できます。'),
 ('verifyPhoneBodyScan','To scan at a restaurant, verify your phone number first. One phone number can only be used for one account.','お店でスキャンするには、先に電話番号を確認してください。1つの電話番号につき1つのアカウントのみ利用できます。'),
 ('verifyPhoneRow','Verify phone number','電話番号を確認'),
 ('existingAccountFound','We found your existing account and signed you in. Restoring your subscription…','既存のアカウントが見つかりログインしました。定期購読を復元しています…'),
 ('errPhoneRequired','Verify your phone number to continue.','続けるには電話番号の確認が必要です。'),
 ('errPhoneInUse','This phone number already belongs to another account.','この電話番号は別のアカウントで使用されています。'),
 ('phoneVerified','Phone verified','電話番号を確認しました'),
 ('deleteNoPhoneBody','Your account and personal data will be removed. This cannot be undone.','アカウントと個人データが削除されます。この操作は元に戻せません。'),
]:
    add(k, en, ja)

# ---- login with email / Google / Apple
for k, en, ja in [
 ('continueGoogle','Continue with Google','Googleで続ける'),
 ('continueApple','Continue with Apple','Appleで続ける'),
 ('orDivider','or','または'),
 ('passwordLabel','Password','パスワード'),
 ('signInEmail','Sign in with email','メールでログイン'),
 ('signInPhoneTitle','Sign in with phone number','電話番号でログイン'),
 ('forgotPassword','Forgot password?','パスワードをお忘れですか？'),
 ('resetSent','If this email has an account, we sent a link to reset the password.','このメールアドレスのアカウントがある場合、パスワード再設定のリンクを送信しました。'),
 ('enterEmailFirst','Enter your email first.','先にメールアドレスを入力してください。'),
 ('errWrongLogin','Wrong email or password.','メールアドレスまたはパスワードが違います。'),
 ('errAccountExistsOther','This email is already used with another sign-in method. Use that method.','このメールアドレスは別のログイン方法で使用されています。その方法でログインしてください。'),
 ('signUpOr','Or create your account with your details','またはご自身の情報でアカウントを作成'),
]:
    add(k, en, ja)

# ---- sign-up with email + password
for k, en, ja in [
 ('passwordHint','At least 6 characters. You will use it to sign in with your email.','6文字以上。メールでログインするときに使います。'),
 ('errEmailInUse','This email already has an account. Use "I already have an account".','このメールアドレスはすでに登録されています。「すでにアカウントをお持ちの方」からログインしてください。'),
 ('errWeakPassword','Choose a password with at least 6 characters.','6文字以上のパスワードを入力してください。'),
 ('emailRequired','Enter a valid email','有効なメールアドレスを入力してください'),
]:
    add(k, en, ja)

# ---- confirm a new phone with an SMS code
for k, en, ja in [
 ('verifyDeviceTitle','Confirm this phone','この端末を確認'),
 ('verifyDeviceBody','For your security, we will send a code to your phone number {phone}. This is needed once on every new phone.','セキュリティのため、電話番号 {phone} にコードを送信します。新しい端末では最初に1回必要です。'),
 ('errDeviceNotTrusted','Confirm this phone with an SMS code first.','先にSMSコードでこの端末を確認してください。'),
 ('deviceConfirmed','This phone is confirmed','この端末を確認しました'),
]:
    add(k, en, ja, {'phone': 'String'} if k == 'verifyDeviceBody' else None)

# ---- permanent printable QR
for k, en, ja in [
 ('qrPrintBtn','Print poster / save as PDF','ポスターを印刷 / PDFで保存'),
 ('qrRegenerate','Create a new QR code','新しいQRコードを作成'),
 ('qrRegenerateWarn','The old printed QR code will stop working. Use this only if the code was copied or misused. Then print the new poster.','印刷済みの古いQRコードは使えなくなります。コードがコピーされたり悪用された場合のみ実行してください。その後、新しいポスターを印刷してください。'),
 ('qrRegenerated','New QR code created. Print the new poster.','新しいQRコードを作成しました。新しいポスターを印刷してください。'),
 ('qrPrintTip','Print this and put it at your counter. Customers must be at your restaurant to use it.','これを印刷してレジに置いてください。お客様は店内にいる場合のみ利用できます。'),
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

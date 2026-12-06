// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'Tabetai';

  @override
  String get tagline => '食べて、もっとお得に';

  @override
  String get tabHome => 'ホーム';

  @override
  String get tabRestaurants => 'レストラン';

  @override
  String get tabScan => 'スキャン';

  @override
  String get tabStamps => 'スタンプ';

  @override
  String get tabProfile => 'プロフィール';

  @override
  String get next => '次へ';

  @override
  String get skip => 'スキップ';

  @override
  String get getStarted => 'はじめる';

  @override
  String get back => '戻る';

  @override
  String get cancel => 'キャンセル';

  @override
  String get confirm => '確認';

  @override
  String get retry => '再試行';

  @override
  String get done => '完了';

  @override
  String get save => '保存';

  @override
  String get submit => '送信';

  @override
  String get openSettings => '設定を開く';

  @override
  String get onb1Title => 'お店が選んだ日に割引';

  @override
  String get onb1Body => '各店が週に決まった曜日の割引を用意しています。';

  @override
  String get onb2Title => 'お店でスキャン';

  @override
  String get onb2Body => 'お店に着いたら、QRコードをスキャンします。';

  @override
  String get onb3Title => 'レシートを撮影';

  @override
  String get onb3Body => 'お会計のレシートをその場で撮影します。ギャラリーの写真は使えません。';

  @override
  String get onb4Title => 'スタンプを集める';

  @override
  String get onb4Body => '割引を利用するたびに、そのお店のスタンプが1つたまります。';

  @override
  String get onb5Title => '25%クーポンをゲット';

  @override
  String get onb5Body => '同じお店で1か月に4個スタンプを集めると、25%オフクーポンがもらえます。';

  @override
  String get phoneLabel => '携帯電話番号';

  @override
  String get sendCode => 'コードを送信';

  @override
  String get codeLabel => '6桁のコード';

  @override
  String get verify => '認証する';

  @override
  String resendIn(int s) {
    return '$s秒後に再送信';
  }

  @override
  String get nameLabel => 'お名前';

  @override
  String get emailLabel => 'メールアドレス（任意）';

  @override
  String get acceptTerms => '利用規約とプライバシーポリシーに同意します';

  @override
  String get createAccount => 'アカウントを作成';

  @override
  String get errWrongCode => 'コードが正しくありません。';

  @override
  String get errTooMany => '試行回数が多すぎます。後でもう一度お試しください。';

  @override
  String get errNetwork => '接続できません。通信環境をご確認ください。';

  @override
  String get errGeneric => 'エラーが発生しました。もう一度お試しください。';

  @override
  String greeting(String name) {
    return 'こんにちは、$nameさん';
  }

  @override
  String get todaysDiscounts => '今日の割引';

  @override
  String get nearYou => '近くのお店';

  @override
  String get noRestaurants => 'このエリアにはまだお店がありません';

  @override
  String get search => 'レストランを検索';

  @override
  String get sortNearest => '近い順';

  @override
  String get sortDiscount => '割引が大きい順';

  @override
  String get sortRated => '評価が高い順';

  @override
  String get openToday => '今日割引あり';

  @override
  String discountPercent(int p) {
    return '$p%オフ';
  }

  @override
  String get discountDays => '割引日';

  @override
  String get menu => 'メニュー';

  @override
  String get ratings => '評価';

  @override
  String get openInMaps => '地図で開く';

  @override
  String get scanHere => 'ここでスキャン';

  @override
  String yourStamps(int n) {
    return 'あなたのスタンプ：$n/4';
  }

  @override
  String get days_0 => '日';

  @override
  String get days_1 => '月';

  @override
  String get days_2 => '火';

  @override
  String get days_3 => '水';

  @override
  String get days_4 => '木';

  @override
  String get days_5 => '金';

  @override
  String get days_6 => '土';

  @override
  String wrongDay(String name, String days) {
    return '$nameの割引日は$daysです。その日にお越しください。';
  }

  @override
  String get useMyCoupon => 'クーポンを使う';

  @override
  String get errTooFar => 'Tabetai対象のお店の近くにいません。';

  @override
  String get errWeakGps => '現在地を確認できません。屋外に移動してもう一度お試しください。';

  @override
  String get errClosed => 'このお店は現在営業時間外です。';

  @override
  String get errAlreadyUsed => '今日はこのお店の割引をすでに利用しました。次の割引日にまたお越しください。';

  @override
  String get errQrExpired => 'このQRコードは期限切れです。スタッフに更新を依頼してください。';

  @override
  String get errQrInvalid => 'TabetaiのQRコードではありません。';

  @override
  String get errBillDuplicate => 'このレシート写真はすでに使用されています。';

  @override
  String get errSuspended => 'アカウントのスキャン機能が一時停止されています。';

  @override
  String get errSubscription => 'Tabetaiをご利用いただくには、プランへの登録が必要です。';

  @override
  String get errMock => '模擬位置情報は使用できません。';

  @override
  String get locTitle => '位置情報を許可';

  @override
  String get locBody => 'Tabetaiはスキャン時のみ、お店にいることを確認するために位置情報を使います。';

  @override
  String get locAllow => '位置情報を許可';

  @override
  String get checkLocation => '位置情報';

  @override
  String get checkDay => '割引日';

  @override
  String get checkRestaurant => 'レストラン';

  @override
  String get scanQrHint => 'お店のQRコードにカメラを向けてください';

  @override
  String get takeBillPhoto => 'お会計のレシートを撮影してください';

  @override
  String get takePhoto => '撮影';

  @override
  String get retake => '撮り直す';

  @override
  String get usePhoto => 'この写真を使う';

  @override
  String get billAmount => '会計金額';

  @override
  String get youSave => '割引額';

  @override
  String get youPay => 'お支払い額';

  @override
  String get billBefore => '会計';

  @override
  String get cancelVisitQ => 'この来店をキャンセルしますか？';

  @override
  String get showCashier => 'レジでこの画面を見せてください';

  @override
  String get holdToClose => '長押しして閉じる';

  @override
  String get closeWarning => '今閉じると、レジで確認できなくなる場合があります。';

  @override
  String get stampEarned => 'スタンプをゲット！';

  @override
  String get couponUnlocked => 'クーポンをゲット！';

  @override
  String couponUnlockedBody(String name) {
    return '$nameで使える25%オフクーポンです。';
  }

  @override
  String get stampsTitle => 'スタンプ';

  @override
  String stampsLeft(int d) {
    return '今月はあと$d日';
  }

  @override
  String get noStamps => '今月のスタンプはありません';

  @override
  String get findRestaurant => 'お店を探す';

  @override
  String get receipts => 'レシート';

  @override
  String get noReceipts => 'レシートはまだありません';

  @override
  String get rate => '評価する';

  @override
  String get rated => '評価済み';

  @override
  String get statusApproved => '承認済み';

  @override
  String get statusEdited => '修正済み';

  @override
  String get statusCancelled => '取り消し';

  @override
  String get reportProblem => '問題を報告';

  @override
  String get editHistory => '修正履歴';

  @override
  String get rateTitle => 'いかがでしたか？';

  @override
  String get rateComment => 'コメント（任意）';

  @override
  String get thanks => 'ありがとうございます！';

  @override
  String get coupons => 'クーポン';

  @override
  String get available => '利用可能';

  @override
  String get used => '使用済み';

  @override
  String get expired => '期限切れ';

  @override
  String validUntil(String d) {
    return '$dまで有効';
  }

  @override
  String get useCoupon => 'クーポンを使う';

  @override
  String get noCoupons => 'クーポンはありません';

  @override
  String get couponRules => '1回限り有効です。その日の割引とは併用できず、スタンプも付きません。';

  @override
  String get badgesTitle => 'バッジと割引';

  @override
  String get savedThisMonth => '今月お得になった金額';

  @override
  String get savedTotal => 'これまでにお得になった金額';

  @override
  String get notifications => 'お知らせ';

  @override
  String get markAllRead => 'すべて既読にする';

  @override
  String get noNotifications => 'お知らせはありません';

  @override
  String get profile => 'プロフィール';

  @override
  String get editProfile => 'プロフィールを編集';

  @override
  String get subscription => 'サブスクリプション';

  @override
  String get manage => '管理';

  @override
  String get restore => '購入を復元する';

  @override
  String get visits => '来店回数';

  @override
  String get stamps => 'スタンプ';

  @override
  String get settings => '設定';

  @override
  String get language => '言語';

  @override
  String get languageJa => '日本語';

  @override
  String get languageEn => 'English';

  @override
  String get pushSettings => '通知';

  @override
  String get prefs => '環境設定';

  @override
  String get privacy => 'プライバシー';

  @override
  String get downloadData => '自分のデータをダウンロード';

  @override
  String get deleteAccount => 'アカウントを削除';

  @override
  String get about => 'アプリについて';

  @override
  String get signOut => 'ログアウト';

  @override
  String get support => 'サポート';

  @override
  String get faq => 'よくある質問';

  @override
  String get terms => '利用規約';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get reportCategory => 'カテゴリ';

  @override
  String get reportWrongAmount => '金額が違っている';

  @override
  String get reportRefused => '割引を断られた';

  @override
  String get reportBill => 'レシートの問題';

  @override
  String get reportOther => 'その他';

  @override
  String get reportText => '問題の内容';

  @override
  String reportSent(String ref) {
    return '報告を送信しました。受付番号 $ref';
  }

  @override
  String get paywallTitle => '食べて、もっとお得に';

  @override
  String get paywallB1 => 'お店が選んだ日に割引';

  @override
  String get paywallB2 => 'スタンプと25%クーポン';

  @override
  String get paywallB3 => 'レシートと評価';

  @override
  String get monthly => '月額';

  @override
  String get yearly => '年額';

  @override
  String get bestValue => 'いちばんお得';

  @override
  String get subscribe => '登録する';

  @override
  String get notNow => 'あとで';

  @override
  String get renewalText => '自動更新されます。ストアの設定からいつでも解約できます。';

  @override
  String get offline => 'オフラインです';

  @override
  String get paused => '割引を一時停止';

  @override
  String minPurchase(String amount) {
    return '最低利用額 $amount';
  }

  @override
  String minPurchaseLong(String amount) {
    return '1回のご利用につき$amount以上が必要です。下回る場合は割引もスタンプもありません。';
  }

  @override
  String get belowMinTitle => '最低利用額に届いていません';

  @override
  String belowMinBody(String bill, String name, String min) {
    return 'レシートの金額を$billと読み取りました。$nameでは割引とスタンプに$min以上のご利用が必要です。';
  }

  @override
  String get belowMinNote => '割引もスタンプも付与されていません。今日の割引の利用回数は消費されません。';

  @override
  String belowMinWarn(String min) {
    return '最低利用額$minに届いていません。この会計では割引もスタンプもありません。';
  }

  @override
  String get belowMinRetake => '金額が違いますか？写真を撮り直す';

  @override
  String get errBelowMin => '会計金額がお店の最低利用額に届いていません。';

  @override
  String get minPurchaseSetting => '最低利用額';

  @override
  String get deleteWarn => 'アカウントと個人データが削除されます。この操作は元に戻せません。';

  @override
  String get deleteSubNote =>
      'アカウントを削除しても、ストアの定期購読は解約されません。App StoreまたはGoogle Playの設定で管理してください。';

  @override
  String get deleteSendCode => 'SMSコードを送信';

  @override
  String get deleteEnterCode => '確認のため、送信された6桁のコードを入力してください。';

  @override
  String get deleteConfirmBtn => 'アカウントを削除する';

  @override
  String get avatarTitle => 'アバターを選択';

  @override
  String get profileSaved => '保存しました';

  @override
  String get nameRequired => '名前を入力してください';

  @override
  String get emailInvalid => '有効なメールアドレスを入力してください';

  @override
  String get phoneReadOnly => '電話番号は変更できません';

  @override
  String get legalPending => 'この文書は公開前に掲載されます。';

  @override
  String get faqQ1 => '割引はどう使いますか？';

  @override
  String get faqA1 =>
      '各店舗は週2日、決まった割引を提供します。お店のQRをスキャンし、お会計を撮影して、結果をレジでお見せください。';

  @override
  String get faqQ2 => '最低利用額とは？';

  @override
  String get faqA2 =>
      '各店舗が500円または1,000円の最低利用額を設定します。未満の場合、割引とスタンプはなく、同じ日にやり直せます。';

  @override
  String get faqQ3 => 'スタンプとクーポンは？';

  @override
  String get faqA3 => '割引利用1回につきスタンプ1個。同じ店舗で1か月に4個集めると、30日間有効の25%クーポンがもらえます。';

  @override
  String get faqQ4 => 'ギャラリーの写真は使えますか？';

  @override
  String get faqA4 => 'いいえ。お会計はカメラでその場で撮影してください。';

  @override
  String get faqQ5 => 'スキャンできないのはなぜ？';

  @override
  String get faqA5 => 'お店から50m以内で、割引日かつ営業中である必要があります。';

  @override
  String get faqQ6 => '訪問を評価するには？';

  @override
  String get faqA6 => '14日以内にレシートを開いて「評価する」をタップしてください。';

  @override
  String get ownerTitle => 'レストラン';

  @override
  String get ownerOverview => '概要';

  @override
  String get ownerMenu => 'メニュー';

  @override
  String get ownerDiscount => '割引';

  @override
  String get ownerTx => '取引';

  @override
  String get ownerReviews => 'レビュー';

  @override
  String get visitsToday => '本日の来店';

  @override
  String get discountGiven => '割引総額';

  @override
  String get flaggedLabel => '要確認';

  @override
  String get visitsLatest => '来店（直近200件）';

  @override
  String get showQr => 'QRコードとポスター';

  @override
  String get qrTitle => '店舗QR';

  @override
  String get qrHint => 'お店専用のQRコードです。ポスターを印刷してレジに置いてください。';

  @override
  String get addDish => '料理を追加';

  @override
  String get editDish => '料理を編集';

  @override
  String get dishName => '料理名';

  @override
  String get dishPrice => '価格（円・任意）';

  @override
  String get dishHidden => '非表示';

  @override
  String get dishLimitTitle => '無料プランの上限です';

  @override
  String get dishLimitBody => '無料プランでは料理は6品までです。プレミアムで無制限になります。';

  @override
  String get discountDaysLabel => '割引日（2日を選択）';

  @override
  String get percentLabel => '割引率';

  @override
  String get scheduleChange => '変更を予約';

  @override
  String get pendingChangeLabel => '予約中の変更';

  @override
  String get changeRule => '変更は2か月に1回で、毎月1日に反映されます。';

  @override
  String get editAmount => '金額を修正';

  @override
  String get cancelVisit => '来店を取消';

  @override
  String get newAmount => '正しい会計額（円）';

  @override
  String get reasonLabel => '理由（必須）';

  @override
  String get actionDone => '完了しました。お客様に通知しました。';

  @override
  String get noItems => 'まだありません';

  @override
  String get ownerNoRestaurant => 'このアカウントの店舗が見つかりません。';

  @override
  String get forceUpdateTitle => 'アップデートが必要です';

  @override
  String get forceUpdateBody => '引き続きご利用いただくにはアップデートしてください。';

  @override
  String get forceUpdateBtn => 'ストアを開く';

  @override
  String get offlineBanner => 'オフラインです';

  @override
  String changeScheduled(String date) {
    return '変更を予約しました。$dateに反映されます。';
  }

  @override
  String get minPurchaseLabel => '最低利用額（500円または1,000円）';

  @override
  String get statusLabel => '状態';

  @override
  String errChangeTooSoon(String date) {
    return '割引は$date以降に再度変更できます。';
  }

  @override
  String get addedDishFirst => '最初の料理を追加';

  @override
  String get moreActions => 'その他';

  @override
  String get errDailyLimit => '本日の割引利用は3回までです。';

  @override
  String get errRateLimited => '試行回数が多すぎます。しばらくしてからお試しください。';

  @override
  String get errVisitOpen => '進行中の来店があります。完了またはキャンセルしてください。';

  @override
  String get errSelfScan => '店舗オーナーは自店で割引を利用できません。';

  @override
  String get errVisitExpired => 'この来店は期限切れです。もう一度スキャンしてください。';

  @override
  String get errBillInvalid => 'この写真は使用できません。お会計をもう一度撮影してください。';

  @override
  String get errBillUnreadable => 'お会計を読み取れませんでした。撮り直してください。';

  @override
  String get errAmountInvalid => '有効な金額を入力してください（300円以上）。';

  @override
  String get errCouponInvalid => 'このクーポンは利用できません。';

  @override
  String get errRatingClosed => '評価期間（14日間）が終了しました。';

  @override
  String get errAlreadyRated => 'この来店はすでに評価済みです。';

  @override
  String get errReauth => 'もう一度電話番号を確認してください。';

  @override
  String get ownerStart => 'レストランを運営しています';

  @override
  String get regTitle => 'レストランを登録';

  @override
  String get regIntro => 'フォームに入力してください。掲載前に審査を行います。';

  @override
  String get secInfo => '店舗情報';

  @override
  String get secLocation => '場所';

  @override
  String get secHours => '営業時間';

  @override
  String get secDiscount => '割引';

  @override
  String get secPhotos => '写真';

  @override
  String get secLicense => '営業許可証';

  @override
  String get nameJaLabel => '店名（日本語）';

  @override
  String get nameEnLabel => '店名（英語・任意）';

  @override
  String get categoryLabel => 'カテゴリ';

  @override
  String get addressLabel => '住所';

  @override
  String get phoneShopLabel => '店舗電話番号（任意）';

  @override
  String get useMyLocation => '現在地を使用（店舗で操作してください）';

  @override
  String get locationSet => '位置を保存しました';

  @override
  String get locationNeeded => '先に位置を設定してください';

  @override
  String get radiusLabel => 'スキャン範囲（m）';

  @override
  String get closedDay => '定休日';

  @override
  String get opensAt => '開店';

  @override
  String get closesAt => '閉店';

  @override
  String get twoDaysNeeded => '割引日を2日選択してください';

  @override
  String get addPhoto => '写真を追加';

  @override
  String get coverPhoto => '最初の写真がカバーになります（最大6枚）';

  @override
  String get licenseHint => '営業許可証の写真をアップロードしてください。スタッフのみが確認します。';

  @override
  String get licenseNeeded => '許可証の写真を追加してください';

  @override
  String get licenseAdded => '許可証の写真を追加しました';

  @override
  String get submitApplication => '審査に申し込む';

  @override
  String get applicationSent => '申し込みを送信しました。審査結果をお知らせします。';

  @override
  String get statusPending => '審査中です。承認されるまで表示されません。';

  @override
  String get statusRejected => '修正が必要です';

  @override
  String get statusPaused => '割引を一時停止中です';

  @override
  String get statusSuspended => '店舗は停止されています。サポートにご連絡ください。';

  @override
  String get pauseDiscounts => '割引を一時停止';

  @override
  String get pauseHint => '一時停止中はスキャンできません（閉店扱い）。';

  @override
  String get restProfile => '店舗プロフィール';

  @override
  String get staffTitle => 'スタッフとアクセス';

  @override
  String get planTitle => 'プランとお支払い';

  @override
  String get menuMore => '店舗メニュー';

  @override
  String get inviteStaff => 'スタッフを招待';

  @override
  String get staffPhone => '電話番号（+81...）';

  @override
  String get roleManager => '店長';

  @override
  String get roleStaff => 'スタッフ（閲覧のみ）';

  @override
  String get staffAdded => 'スタッフを追加しました';

  @override
  String get staffInvited => '招待を保存しました。登録後に有効になります。';

  @override
  String get staffRemove => '削除';

  @override
  String get staffNone => 'スタッフはまだいません（最大5名）';

  @override
  String get staffLimit => 'スタッフは5名までです。';

  @override
  String get planFree => '無料';

  @override
  String get planPremium => 'プレミアム';

  @override
  String get planCurrent => '現在のプラン';

  @override
  String get planFreeBody => '料理6品まで。手数料なし。';

  @override
  String get planPremiumBody => '料理数無制限と分析機能。価格は後日発表。';

  @override
  String get planSoon => 'プレミアムは近日公開';

  @override
  String get replyReview => '返信';

  @override
  String get replyHint => '返信（200文字まで・1回のみ）';

  @override
  String get yourReply => 'あなたの返信';

  @override
  String get reportReview => '報告';

  @override
  String get reportReviewHint => 'このレビューが不適切な理由';

  @override
  String get reportReviewSent => '報告を送信しました。';

  @override
  String get errStaffLimit => 'スタッフは5名までです。';

  @override
  String get errAlreadyReplied => 'このレビューにはすでに返信済みです。';

  @override
  String get errAlreadyRegistered => 'すでに登録されています。';

  @override
  String get catSushi => '寿司';

  @override
  String get catRamen => 'ラーメン';

  @override
  String get catIzakaya => '居酒屋';

  @override
  String get catCafe => 'カフェ';

  @override
  String get catYakiniku => '焼肉';

  @override
  String get catNoodles => 'うどん・そば';

  @override
  String get catOther => 'その他';

  @override
  String get haveAccount => 'すでにアカウントをお持ちの方';

  @override
  String get signInTitle => 'ログイン';

  @override
  String get signInBody => 'アカウントの電話番号を入力してください。';

  @override
  String get verifyPhoneTitle => '電話番号を確認';

  @override
  String get verifyPhoneBody =>
      'ありがとうございます！割引を使うために電話番号を確認してください。1つの電話番号につき1つのアカウントのみ利用できます。';

  @override
  String get verifyPhoneBodyScan =>
      'お店でスキャンするには、先に電話番号を確認してください。1つの電話番号につき1つのアカウントのみ利用できます。';

  @override
  String get verifyPhoneRow => '電話番号を確認';

  @override
  String get existingAccountFound => '既存のアカウントが見つかりログインしました。定期購読を復元しています…';

  @override
  String get errPhoneRequired => '続けるには電話番号の確認が必要です。';

  @override
  String get errPhoneInUse => 'この電話番号は別のアカウントで使用されています。';

  @override
  String get phoneVerified => '電話番号を確認しました';

  @override
  String get deleteNoPhoneBody => 'アカウントと個人データが削除されます。この操作は元に戻せません。';

  @override
  String get continueGoogle => 'Googleで続ける';

  @override
  String get continueApple => 'Appleで続ける';

  @override
  String get orDivider => 'または';

  @override
  String get passwordLabel => 'パスワード';

  @override
  String get signInEmail => 'メールでログイン';

  @override
  String get signInPhoneTitle => '電話番号でログイン';

  @override
  String get forgotPassword => 'パスワードをお忘れですか？';

  @override
  String get resetSent => 'このメールアドレスのアカウントがある場合、パスワード再設定のリンクを送信しました。';

  @override
  String get enterEmailFirst => '先にメールアドレスを入力してください。';

  @override
  String get errWrongLogin => 'メールアドレスまたはパスワードが違います。';

  @override
  String get errAccountExistsOther =>
      'このメールアドレスは別のログイン方法で使用されています。その方法でログインしてください。';

  @override
  String get signUpOr => 'またはご自身の情報でアカウントを作成';

  @override
  String get passwordHint => '6文字以上。メールでログインするときに使います。';

  @override
  String get errEmailInUse =>
      'このメールアドレスはすでに登録されています。「すでにアカウントをお持ちの方」からログインしてください。';

  @override
  String get errWeakPassword => 'より安全なパスワードにしてください。8文字以上で、大文字と記号を含めてください。';

  @override
  String get emailRequired => '有効なメールアドレスを入力してください';

  @override
  String get verifyDeviceTitle => 'この端末を確認';

  @override
  String verifyDeviceBody(String phone) {
    return 'セキュリティのため、電話番号 $phone にコードを送信します。新しい端末では最初に1回必要です。';
  }

  @override
  String get errDeviceNotTrusted => '先にSMSコードでこの端末を確認してください。';

  @override
  String get deviceConfirmed => 'この端末を確認しました';

  @override
  String get qrPrintBtn => '印刷';

  @override
  String get qrRegenerate => '新しいQRコードを作成';

  @override
  String get qrRegenerateWarn =>
      '印刷済みの古いQRコードは使えなくなります。コードがコピーされたり悪用された場合のみ実行してください。その後、新しいポスターを印刷してください。';

  @override
  String get qrRegenerated => '新しいQRコードを作成しました。新しいポスターを印刷してください。';

  @override
  String get qrPrintTip => 'これを印刷してレジに置いてください。お客様は店内にいる場合のみ利用できます。';

  @override
  String get tabNearby => '近く';

  @override
  String get menuTitle => 'メニュー';

  @override
  String get menuActivate => 'Tabetaiを有効にする';

  @override
  String get menuActivateSub => '割引とスタンプを使えるようにします';

  @override
  String get menuPlan => 'Tabetaiプラン';

  @override
  String get menuPlanActive => '有効';

  @override
  String get menuUpgrade => 'アップグレード';

  @override
  String get menuActive => '有効';

  @override
  String get menuHome => 'ホーム';

  @override
  String get menuStamps => 'マイスタンプ';

  @override
  String get menuReceipts => 'マイレシート';

  @override
  String get menuFavourites => 'お気に入り';

  @override
  String get menuReport => '月次レポート';

  @override
  String get menuNew => 'NEW';

  @override
  String get menuRate => 'アプリを評価';

  @override
  String get menuShare => 'アプリをシェア';

  @override
  String get menuSoon => '近日公開';

  @override
  String get homeMorning => 'おはようございます';

  @override
  String get homeAfternoon => 'こんにちは';

  @override
  String get homeEvening => 'こんばんは';

  @override
  String get homeToday => '今日';

  @override
  String get homeTotalSaved => '累計の節約額';

  @override
  String get homeStampsProgress => '進行中のスタンプカード';

  @override
  String get homeSeeAll => 'すべて見る ›';

  @override
  String homeCouponsReady(num n) {
    return '$n枚のクーポンが使えます';
  }

  @override
  String get homeDiscountToday => '今日の割引';

  @override
  String get homeNearest => '近くのレストラン';

  @override
  String homeStampsAt(num n) {
    return 'スタンプ$n個';
  }

  @override
  String errLoad(String code) {
    return '読み込めませんでした（$code）。もう一度お試しください。';
  }

  @override
  String get stampsHeader => 'マイスタンプカード';

  @override
  String get stampsRule => '同じお店で4スタンプ = 25%クーポン（30日間有効）';

  @override
  String get stampsCounterCoupons => 'クーポン';

  @override
  String get stampsCounterProgress => '進行中';

  @override
  String get stampsCounterRestaurants => 'お店';

  @override
  String get stampsSearch => 'お店を検索...';

  @override
  String get stampsAll => 'すべて';

  @override
  String get stampsCouponsReady => '使えるクーポン 🎉';

  @override
  String get stampsInProgress => '進行中';

  @override
  String get stampsCouponTag => 'クーポン';

  @override
  String get stampsUnlocked => '🎉 25%クーポンが届きました';

  @override
  String stampsMoreVisit(num n) {
    return '今月あと$n回の来店で25%クーポン';
  }

  @override
  String get rstDiscountOnly => '今日の割引のみ';

  @override
  String get rstFilterByDay => '曜日で絞り込み';

  @override
  String get rstAll => 'すべてのお店';

  @override
  String get rstOpenToday => '本日割引';

  @override
  String get rstOff => 'OFF';

  @override
  String get rstSearch => 'お店・ジャンルを検索';

  @override
  String rstTodayCount(num n) {
    return '今日割引のお店 $n件';
  }

  @override
  String detNext(Object day) {
    return '次回：$day';
  }

  @override
  String get detGoThere => '行く';

  @override
  String get detRatings => '評価とレビュー';

  @override
  String get detVerified => '実際に来店した人のみ';

  @override
  String detRatingsCount(Object n) {
    return '$n件の評価';
  }

  @override
  String get detTodayBanner => '今日は割引日です！';

  @override
  String get detDiscountDays => '割引日';

  @override
  String get nbDistance => '距離';

  @override
  String nbCount(Object n) {
    return 'レストラン（$n）';
  }

  @override
  String nbKm(Object km) {
    return '$km km';
  }

  @override
  String get rcptTitle => 'マイレシート';

  @override
  String get rcptSub => '適用した割引の一覧です。金額に誤りがある場合は、お店にレシートを見せてください。';

  @override
  String get rcptTotalSaved => '節約合計';

  @override
  String get rcptVisits => '来店';

  @override
  String get rcptAll => 'すべて';

  @override
  String get rcptToRate => '未評価';

  @override
  String get rcptPaid => 'お支払い';

  @override
  String get rcptSavedLine => '節約';

  @override
  String get rcptBillTotal => '会計合計';

  @override
  String get rcptDiscount => '割引';

  @override
  String get rcptYourRating => 'あなたの評価';

  @override
  String get notifSub => 'プッシュ通知でも届きます。';

  @override
  String get cpnTitle => 'マイクーポン';

  @override
  String get cpnSub => '同じお店でスタンプを4個集めるともらえます。';

  @override
  String get cpnReady => '使えるクーポン';

  @override
  String get cpnNext => 'もうすぐ期限';

  @override
  String cpnDaysLeft(num n) {
    return 'あと$n日';
  }

  @override
  String cpnIn(num n) {
    return 'あと$n日';
  }

  @override
  String get cpnOff => 'OFF';

  @override
  String get cpnWholeBill => 'お会計全体がオフ';

  @override
  String get cpnHow => '使い方';

  @override
  String get cpnStep1 => 'QRコードをスキャン';

  @override
  String get cpnStep2 => 'レシートを撮影';

  @override
  String get cpnStep3 => '合計を確認';

  @override
  String get cpnStep4 => '画面を見せてお支払い';

  @override
  String get cpnNoStamp => 'クーポン利用ではスタンプは付きません';

  @override
  String get bdgCurrent => '現在のバッジ';

  @override
  String bdgSaved(Object amount) {
    return '$amount節約';
  }

  @override
  String get bdgNext => '次のバッジ';

  @override
  String bdgToGo(Object amount) {
    return 'あと$amount';
  }

  @override
  String get bdgAll => 'すべてのバッジ（10）';

  @override
  String get bdgEarned => '獲得';

  @override
  String get bdgLocked => '未獲得';

  @override
  String get bdgTag => '現在';

  @override
  String get mrTitle => '月次レポート';

  @override
  String get mrSub => '割引の履歴';

  @override
  String get mrExport => 'PDFで出力';

  @override
  String get mrSavedMonth => '今月の節約額';

  @override
  String get mrVisits => '来店';

  @override
  String get mrDiscount => '割引';

  @override
  String get prfCouponsUsed => '使用クーポン';

  @override
  String get prfStampsTotal => 'スタンプ合計';

  @override
  String get prfRestaurants => 'お店';

  @override
  String get prfTotalSaved => '節約合計';

  @override
  String get prfNextBadge => '次のバッジ';

  @override
  String get stNotifications => '通知';

  @override
  String get stDiscountAlerts => '割引日のお知らせ';

  @override
  String get stDiscountAlertsSub => 'お気に入りのお店が今日割引のとき';

  @override
  String get stCouponRem => 'クーポンのリマインド';

  @override
  String get stCouponRemSub => 'クーポンの期限前';

  @override
  String get stVisitsSub => 'レシートと評価';

  @override
  String get stPrefs => '設定';

  @override
  String get stPrivacy => 'プライバシー';

  @override
  String get stAccount => 'アカウント';

  @override
  String get stSupport => 'サポート';

  @override
  String get stLegal => '法的情報';

  @override
  String get pwKicker => 'TABETAIを有効にする';

  @override
  String get pwHeadline => '食べて、もっとお得に';

  @override
  String get pwSub => '登録は無料です。お出かけ前に有効にすると、割引・スタンプ・クーポンが使えます。';

  @override
  String get pwExample => '例：3,200円のお会計が25%オフで800円お得。1回の食事で月額分がまかなえます。';

  @override
  String get pwB1T => '提携レストランで毎日割引';

  @override
  String get pwB1 => '各店の割引日に15〜25%オフ。行く前に曜日を確認しましょう。';

  @override
  String get pwB2T => 'スタンプと25%クーポン';

  @override
  String get pwB2 => '来店ごとにスタンプが貯まり、同じお店で4つ集めると30日間有効の25%クーポンがもらえます。';

  @override
  String get pwB3T => 'バッジと月次レポート';

  @override
  String get pwB3 => '節約額を記録し、バッジを集めて、月ごとのレポートを出力できます。';

  @override
  String get pwB4T => '信頼できる評価';

  @override
  String get pwB4 => '実際に行ったお店だけを評価できるので、レビューは安心です。';

  @override
  String get wlTitle => 'Tabetaiをどう使いますか？';

  @override
  String get wlSub => 'ひとつ選んで始めましょう。';

  @override
  String get wlEat => '食べたい';

  @override
  String get wlEatSub => '毎日の割引があるお店を探して、スタンプとクーポンを貯めましょう。';

  @override
  String get wlRest => '飲食店です';

  @override
  String get wlRestSub => '新しい常連さんを増やしましょう。無料・手数料なし。';

  @override
  String get wlTagline => '食べて、もっとお得に';

  @override
  String get wlHave => 'アカウントをお持ちですか？';

  @override
  String get wlLogin => 'ログイン';

  @override
  String get wlAgree => '続けると、次に同意したことになります：';

  @override
  String get wlAnd => 'と';

  @override
  String stepOf(int n, int total) {
    return 'ステップ $n / $total';
  }

  @override
  String get stepTastes => '好み';

  @override
  String get stepLocation => '場所';

  @override
  String get stepAlerts => '通知';

  @override
  String get stepHow => '使い方';

  @override
  String get tastesTitle => '好きな食べ物は？';

  @override
  String get tastesSub => 'いくつか選ぶと、そのお店を先に表示します。あとで変更できます。';

  @override
  String continueN(int n) {
    return '続ける（$n）';
  }

  @override
  String get locTitle2 => 'どこで食べますか？';

  @override
  String get locSub => '現在地をもとに、近くのお店と割引を表示します。';

  @override
  String get locUse => '現在地を使う';

  @override
  String get locSearch => '市区町村・都道府県を検索';

  @override
  String locContinue(String city) {
    return '$cityで続ける';
  }

  @override
  String get alertsTitle => '割引を見逃さない';

  @override
  String get alertsSub => '気になる情報をプッシュ通知とアプリ内メッセージでお届けします。';

  @override
  String get alertsOn => '通知をオンにする';

  @override
  String get alertsLater => 'あとで';

  @override
  String get how1 => 'お店のQRをスキャン';

  @override
  String get how1b => 'お店でTabetaiのQRコードをスキャンします。お店にいる方だけが割引を使えます。';

  @override
  String get how2 => 'レシートを撮影';

  @override
  String get how2b =>
      'お会計をその場で撮影します（ギャラリーの写真は使えません）。合計金額は自動で読み取るので、内容をご確認ください。';

  @override
  String get how3 => 'お得にお支払い、スタンプも貯まる';

  @override
  String get how3b => '割引はすぐに適用されます。同じお店でスタンプを4個集めると25%クーポン、節約額に応じてバッジも手に入ります。';

  @override
  String welcomeToast(String name) {
    return 'Tabetaiへようこそ、$nameさん！';
  }

  @override
  String get stepAccount => 'アカウント';

  @override
  String get rdDashboard => '店舗ダッシュボード';

  @override
  String get rdFree => '無料プラン';

  @override
  String get rdPremium => 'プレミアム';

  @override
  String rdAttention(int n) {
    return '確認が必要な取引が$n件あります';
  }

  @override
  String get rdAttentionSub => '内容を確認し、誤りがあれば修正してください';

  @override
  String get rdToday => '今日';

  @override
  String get rd7 => '7日間';

  @override
  String get rd30 => '30日間';

  @override
  String get rdCustomers => 'Tabetai来店客数';

  @override
  String get rdRevenue => 'Tabetai経由の売上';

  @override
  String get rdAfterDisc => '割引後';

  @override
  String get rdDiscGiven => '割引額';

  @override
  String get rdCostOffer => 'オファーの費用';

  @override
  String get rdAvgBill => '平均会計';

  @override
  String get rdPerCustomer => '1人あたり';

  @override
  String get rdVisitsPerDay => '曜日別の来店数';

  @override
  String rdVisitsN(int n) {
    return '$n件';
  }

  @override
  String get rdDiscDay => '割引日';

  @override
  String get rdOtherDay => 'その他の日';

  @override
  String get rdStampsCoupons => 'スタンプとクーポン';

  @override
  String get rdCouponsUsed => '使用クーポン';

  @override
  String get rdVisitsCol => '来店';

  @override
  String get rdLogout => 'ログアウト';

  @override
  String get rdFooter => 'Tabetai for Restaurants · v1.0.0';

  @override
  String get rdProfile => '店舗プロフィール';

  @override
  String get rdQr => '店舗QRコード';

  @override
  String get rdStaff => 'スタッフとアクセス';

  @override
  String get rdPlan => 'プランと請求';

  @override
  String get rdHelp => 'ヘルプセンター';

  @override
  String get rdContact => 'お問い合わせ / 問題を報告';

  @override
  String get txTitle => '取引';

  @override
  String get txSub => 'Tabetaiで支払われたすべての来店です。誤りがあればタップして修正できます。';

  @override
  String get txAll => 'すべて';

  @override
  String txToCheck(String n) {
    return '要確認（$n）';
  }

  @override
  String get txFixed => '修正済み';

  @override
  String get txVerified => '確認済み';

  @override
  String get txReview => '要確認';

  @override
  String get raHeadline => '空いている日にお客様を。手数料ゼロ。';

  @override
  String get raChip1 => '加入無料';

  @override
  String get raChip2 => '手数料0%';

  @override
  String get raChip3 => '割引日は自由に設定';

  @override
  String get stAppReceived => '申請を受け付けました';

  @override
  String get stAppSub => 'アプリに表示する前にすべてのお店を審査します。1〜3営業日かかります。';

  @override
  String get stStep1 => '申請送信';

  @override
  String get stStep2 => '審査中';

  @override
  String get stStep3 => '承認';

  @override
  String get stStep4 => '公開';

  @override
  String get stNeedsChanges => '修正が必要です';

  @override
  String mnDishesUsed(int n, int max) {
    return '$n / $max 品';
  }

  @override
  String get mnGetPremium => 'プレミアムで品数無制限に';

  @override
  String get dcCurrent => '現在の割引';

  @override
  String get rvAverage => '平均評価';

  @override
  String rvCount(int n) {
    return '$n件のレビュー';
  }

  @override
  String get txDetail => '取引';

  @override
  String get txPaid => 'お客様のお支払い';

  @override
  String get txBill => '会計';

  @override
  String get txDiscount => '割引';

  @override
  String get txStamp => 'スタンプ';

  @override
  String get txHistory => '履歴';

  @override
  String get txCorrect => '金額は正しい';

  @override
  String get mrTitle2 => '月次レポート';

  @override
  String get mrOwnerSub => '今月のTabetaiの成果';

  @override
  String get mrNewCustomers => '来店';

  @override
  String get mrDiscountMonth => '今月の割引額';

  @override
  String get mrCancelled => 'キャンセル';

  @override
  String get mrCorrected => '修正';

  @override
  String get favTitle => 'お気に入り';

  @override
  String get favEmpty => 'お気に入りはまだありません';

  @override
  String get favEmptySub => 'お店のハートをタップして保存しましょう。';

  @override
  String get myLocation => '現在地';

  @override
  String get rateAppTitle => 'Tabetaiを気に入りましたか？';

  @override
  String get rateAppSub => '星をタップして評価してください。';

  @override
  String get rateAppSend => 'ストアで評価する';

  @override
  String get rateAppLater => 'あとで';

  @override
  String regStepOf(int n) {
    return 'ステップ $n / 7';
  }

  @override
  String get regNext => '次へ';

  @override
  String get stAccount7 => 'アカウント';

  @override
  String get stRestaurant7 => 'お店の情報';

  @override
  String get stLocation7 => '場所';

  @override
  String get stHoursDisc7 => '営業時間と割引';

  @override
  String get stPhotos7 => '写真';

  @override
  String get stOwnership7 => 'オーナー確認';

  @override
  String get stReview7 => '確認して送信';

  @override
  String get regAccountSub => 'このアカウントで申し込みます。';

  @override
  String get ownershipHint => '営業許可証など、お店を運営している証明の写真をアップロードしてください。';

  @override
  String get ownershipConfirm => '私はオーナーまたは正式な代理人です。';

  @override
  String get agreeAll => '内容は正確で、利用規約・プライバシーポリシー・パートナー契約（割引の提供を含む）に同意します。';

  @override
  String get agreeNeeded => '同意してください。';

  @override
  String get ownershipNeeded => 'オーナーまたは代理人であることを確認してください。';

  @override
  String get editLink => '編集';

  @override
  String get roleLabel => 'あなたの役割';

  @override
  String get roleOwner => 'オーナー';

  @override
  String get roleRep => '正式な代理人';

  @override
  String get bizNameLabel => '登録事業者名';

  @override
  String get bizNameNeeded => '事業者名を入力してください。';

  @override
  String get corpLabel => '法人番号（13桁・任意）';

  @override
  String get corpInvalid => '法人番号は13桁で入力してください。';

  @override
  String get adminTitle => '申請一覧';

  @override
  String get adminNone => '承認待ちの申請はありません。';

  @override
  String get adminApprove => '承認';

  @override
  String get adminReject => '却下';

  @override
  String get adminReason => '理由（オーナーに表示されます）';

  @override
  String get adminNoLicense => '許可証の写真がありません。';

  @override
  String get partnerTitle => 'パートナー契約';

  @override
  String get partnerBody =>
      '1. 契約の当事者\nこの規約は、Tabetaiと申し込みをするお店との間のものです。\n\n2. 割引\nお店は、申込みで選んだ割引（割引率・曜日2日・最低購入額）を、その曜日に確認済みの来店をしたすべてのTabetaiのお客様に提供します。割引を断ったり、減らしたり、条件を追加したりすることはできません。\n\n3. 割引の変更\n割引はアプリから変更できます。変更は翌月1日から有効になり、2か月に1回まで行えます。\n\n4. 正確な情報\nお店は、送信した情報・写真・確認書類が真実であること、およびオーナーまたは正式な代理人であることを確認します。\n\n5. 料金\n参加は無料です。Tabetaiは売上の手数料を取りません。有料プランがある場合は、選ぶ前にアプリに表示されます。\n\n6. 確認と訂正\nお客様のレシートは自動で読み取られます。お店は確認が必要な取引を見直し、理由を添えてアプリ内で金額の訂正や取引の取り消しができます。\n\n7. 停止\n誤った情報の提供、割引の拒否、お客様への不当な扱いがあった場合、Tabetaiはお店を非表示または停止することがあります。\n\n8. 退会\nお店は、サポートに連絡することでいつでも参加をやめられます。すでにお客様が獲得した割引は引き続き提供する必要があります。';

  @override
  String get partnerDraftNote => '仮の文面です。正式な法的文面は公開前に追加されます。';

  @override
  String get draftSave => '保存して後で続ける';

  @override
  String get draftSaved => '下書きを保存しました。申込みは続きから再開できます。';

  @override
  String get resumeApplication => '申込みを続ける';

  @override
  String get planBenefit1 => '売上の手数料なし';

  @override
  String get planBenefit2 => 'メニュー数無制限';

  @override
  String get planBenefit3 => '追加の分析';

  @override
  String planItemsIncluded(int n) {
    return 'メニュー$n品まで無料';
  }

  @override
  String planItemsUsed(int used, int max) {
    return '$used / $max 品を使用中';
  }

  @override
  String get planGetUnlimited => '無制限にする';

  @override
  String get planActive => '有効';

  @override
  String planPremiumNoLimit(int n) {
    return '$n品 · 上限なし';
  }

  @override
  String get planYourMenu => 'あなたのメニュー';

  @override
  String get planManageMenu => 'メニューを管理';

  @override
  String get planCurrentPlan => '現在のプラン';

  @override
  String get rdStampsGiven => '付与したスタンプ';

  @override
  String get planBuyTitle => 'メニュー数を無制限に';

  @override
  String get planMonthly => '月額';

  @override
  String get planYearly => '年額';

  @override
  String get planUpgrade => 'アップグレード';

  @override
  String get planRestore => '購入を復元';

  @override
  String get planStoreOff => '現在ストアを利用できません。後でもう一度お試しください。';

  @override
  String get planManageBilling => 'お支払いの管理';

  @override
  String get planRenews => '次回更新日';

  @override
  String get planPlanLabel => 'プラン';

  @override
  String get planPending => 'お支払いを確認しました。まもなくプレミアムが反映されます。';

  @override
  String get bk1 => 'お得に外食';

  @override
  String get bh1 => '毎回のお会計が最大**25%オフ**';

  @override
  String get bp1 => '近くのお店で本物の割引。行く前に、いくら節約できるかがわかります。';

  @override
  String get bk2 => '行く前にチェック';

  @override
  String get bh2 => '**あなたに合う曜日**に割引';

  @override
  String get bp2 => 'お店ごとに割引の曜日が決まっています。今日を確認して、先の予定も立てて、うっかり払いすぎを防ぎましょう。';

  @override
  String get bk3 => '通うほどお得';

  @override
  String get bh3 => 'スタンプ4つで**25%クーポン**';

  @override
  String get bp3 => '来店ごとにスタンプが1つ。同じお店で4つ貯めると、いつでも使えるクーポンがもらえます。';

  @override
  String get bk4 => 'かんたん3ステップ';

  @override
  String get bh4 => 'スキャン。撮影。**節約。**';

  @override
  String get bp4 => 'コードの入力も、アプリの切り替えも不要。数秒で終わります。';

  @override
  String get bk5 => '貯まるのが見える';

  @override
  String get bh5 => '**節約額がどんどん増える**';

  @override
  String get bp5 => '毎月の節約額を確認して、バッジを集めましょう。無料アカウントを作って、次の食事から始めましょう。';

  @override
  String get bCreate => '無料アカウントを作成';

  @override
  String get bHaveAcct => 'すでにアカウントをお持ちですか？';

  @override
  String get bLogIn => 'ログイン';

  @override
  String get bFine => '登録無料 · 約1分で完了';

  @override
  String get rk1 => 'お客様を増やす';

  @override
  String get rh1 => '**空いている曜日**を満席に';

  @override
  String get rp1 => '曜日を選んで、それぞれに割引を設定。お店が必要な日にお客様が来ます。';

  @override
  String get rk2 => 'リスクなし';

  @override
  String get rh2 => '参加無料。**手数料ゼロ。**';

  @override
  String get rp2 => 'お客様ごと・注文ごとの手数料はありません。売上はすべてお店のものです。';

  @override
  String get rk3 => 'リピーター作りも';

  @override
  String get rh3 => '初来店を**常連**に変える';

  @override
  String get rp3 => 'スタンプカードと25%クーポンで、お客様がまた来る理由をつくります。';

  @override
  String get rk4 => '本物のお客様だけ';

  @override
  String get rh4 => 'すべての割引は**確認済み**';

  @override
  String get rp4 => 'お客様はQRをスキャンし、その場でレシートを撮影します。偽の来店もトラブルもありません。';

  @override
  String get rk5 => 'すべて把握できる';

  @override
  String get rh5 => 'シンプルな**ダッシュボード**';

  @override
  String get rp5 => '来店数・売上・レビューを確認し、金額の訂正や月次レポートの出力もできます。申し込みは約5分です。';

  @override
  String get rApply => '今すぐ無料で申し込む';

  @override
  String get rHaveAcct => 'すでにパートナーですか？';

  @override
  String get rFine => '無料 · カード不要 · 約5分';

  @override
  String get stNewNearby => '近くの新しいお店';

  @override
  String get stNewNearbySub => 'お近くに新しい提携店ができたとき';

  @override
  String get stMonthly => '月間節約レポート';

  @override
  String get stMonthlySub => '節約額のまとめをメールでお届け';

  @override
  String get stUnits => '距離の単位';

  @override
  String get stUseGps => 'GPSを使う';

  @override
  String get stUseGpsSub => '近くのお店の表示にのみ使います';

  @override
  String get stPersonal => 'おすすめのパーソナライズ';

  @override
  String get stPersonalSub => '利用履歴をもとにお店を提案します';

  @override
  String get stDeleteSub => 'スタンプ、クーポン、バッジが完全に削除されます';

  @override
  String get termsOfService => '利用規約';

  @override
  String get logOut => 'ログアウト';

  @override
  String get rateAppSelect => '評価を選んでください';

  @override
  String get rateAppThanks => 'ありがとうございます！';

  @override
  String get allCategories => 'すべてのカテゴリ';

  @override
  String get nbTitle => 'レストラン';

  @override
  String get nbLegendDiscount => '本日割引';

  @override
  String get nbLegendNone => '割引なし';

  @override
  String get nbLegendYou => '現在地';

  @override
  String get dishDescription => '説明（任意）';

  @override
  String get menuMain => 'メイン';

  @override
  String get menuStarter => '前菜';

  @override
  String get menuDessert => 'デザート';

  @override
  String get menuDrinks => 'ドリンク';

  @override
  String get noDishes => 'まだ料理がありません';

  @override
  String get tagGreatFood => '料理が最高';

  @override
  String get tagGoodValue => 'コスパが良い';

  @override
  String get tagFriendlyStaff => 'スタッフが親切';

  @override
  String get tagFastService => '提供が早い';

  @override
  String get tagDiscountEasy => '割引がスムーズ';

  @override
  String get agoToday => '今日';

  @override
  String agoDays(int n) {
    return '$n日前';
  }

  @override
  String agoWeeks(int n) {
    return '$n週間前';
  }

  @override
  String agoMonths(int n) {
    return '$nか月前';
  }

  @override
  String get rateStood => '良かった点は？（任意）';

  @override
  String get detVerifiedVisit => '確認済みの来店';

  @override
  String get reviewYou => 'あなた';

  @override
  String get noReviews => 'まだレビューがありません';

  @override
  String get scanQrTitle => 'お店のQRをスキャン';

  @override
  String get scanQrSub => 'お店のTabetaiのQRコードをスキャンしてください。';

  @override
  String get scanFoundTitle => '現在地';

  @override
  String get scanOffToday => '本日のお会計が割引になります。';

  @override
  String get scanTakeBillHint => 'レシートを撮影して割引を適用しましょう。';

  @override
  String get scanTakeBill => 'レシートを撮影する';

  @override
  String get billTitle => 'レシートの撮影';

  @override
  String get billHint => 'レシートを平らに置き、日付と合計金額が見えるようにしてください。';

  @override
  String get billLive => 'ライブカメラのみ。ギャラリーの写真は使えません。';

  @override
  String get readingTitle => 'レシートを読み取り中...';

  @override
  String get readingSub => '日付と合計金額を探しています。';

  @override
  String get chkTitle => '内容を確認';

  @override
  String get chkPhoto => '写真を添付済み';

  @override
  String get chkPhotoHint => '日付と合計金額をレシートと照合してください。タップで編集できます。';

  @override
  String get retakePhoto => '撮り直す';

  @override
  String get chkTotal => 'レシートの合計金額';

  @override
  String get chkDate => 'レシートの日付';

  @override
  String confirmApply(int pct) {
    return '確認して$pct%割引を適用';
  }

  @override
  String get scanNoBill => 'レシートがありません';

  @override
  String get billNoBillBtn => 'レシートなし';

  @override
  String get nbTitle2 => 'レシートがなくても大丈夫';

  @override
  String get nbSub1 => 'スタッフに合計金額を聞いて入力してください。お店が確認するまでこの来店は';

  @override
  String get nbSub2 => '要確認';

  @override
  String get nbSub3 => 'になります。';

  @override
  String get nbConfirm => '日付と金額が正しいことを確認しました。お店が確認する場合があることを理解しています。';

  @override
  String get cashPaid => '新しい金額をお支払いください';

  @override
  String cashApplied(int pct) {
    return '$pct%割引適用済み · 新しい金額をお支払いください';
  }

  @override
  String get cashDate => '日付';

  @override
  String get cashPay => 'お支払い';

  @override
  String get cashSave => '割引額';

  @override
  String get cashReceipt => 'レシート番号';

  @override
  String get cashAi => 'AIがレシートを確認';

  @override
  String get cashNoBill => 'レシートなし';

  @override
  String get cashVerified => '確認済み';

  @override
  String get cashReview => '要確認';

  @override
  String get cashValid => '有効時間';

  @override
  String get cashNote => '店員が画面を確認してから閉じてください';

  @override
  String get unrTitle => 'レシートを読み取れませんでした';

  @override
  String get unrWhen => '次のような場合に起こります：';

  @override
  String get unrB1 => '写真がぼやけている、または暗い';

  @override
  String get unrB2 => '日付または合計が切れている';

  @override
  String get unrB3 => 'レシートがしわくちゃ、または手書き';

  @override
  String get unrBody =>
      '明るい場所でもう一度撮影するか、日付と合計金額を自分で入力してください。入力内容の確認をお願いし、お店が後で確認することがあります。';

  @override
  String get unrManual => '手入力する';

  @override
  String get rcptHow => '入力方法';

  @override
  String get rcptAi => 'AIがレシートを確認';

  @override
  String get rcptManual => '手入力';

  @override
  String get rcptNoBill => 'レシートなし（要確認）';

  @override
  String get rcptNumber => 'レシート番号';

  @override
  String get rcptVerified => '確認済み';

  @override
  String get rcptBillPhoto => 'レシート写真';

  @override
  String rcptRateNote(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '評価できるのはあと$n日です。',
      zero: '今日が評価の最終日です。',
    );
    return '$_temp0';
  }

  @override
  String rcptHowWas(String name) {
    return '$nameはいかがでしたか？';
  }

  @override
  String cpnUntil(String date) {
    return '$dateまで';
  }

  @override
  String get cpnRedeemed => '使用済み';

  @override
  String get rcptReportBtn => '問題を報告・修正を依頼する';

  @override
  String get cpnOffWhole => 'お会計全体が割引';

  @override
  String get cpnS1t => 'QRコードをスキャン';

  @override
  String get cpnS1d => 'お店のQRコードをスキャンしてください。';

  @override
  String get cpnS2t => 'レシートを撮影';

  @override
  String get cpnS2d => 'カメラでその場で撮影します。レシートがない場合は合計を入力できます。';

  @override
  String get cpnS3t => '合計を確認';

  @override
  String cpnS3d(int pct) {
    return '$pct%が自動で割引されます。';
  }

  @override
  String get cpnS4t => '画面を見せて支払い';

  @override
  String get cpnS4d => 'スマホに表示された新しい金額をお支払いください。';

  @override
  String get cpnKnow => 'ご注意';

  @override
  String get cpnNoStampT => 'このクーポンではスタンプは付きません';

  @override
  String cpnNoStampD(String name) {
    return '使用しても$nameのスタンプカードにはスタンプが追加されません。';
  }

  @override
  String get cpnNoComboT => '毎日の割引とは併用できません';

  @override
  String cpnNoComboD(String name, int pct) {
    return '$nameではこれらの曜日に$pct%割引があります。このクーポンはどの曜日でも使えますが、その割引とは併用できません。';
  }

  @override
  String get cpnDaysLbl => '割引日：';

  @override
  String get cpnOnce => '1クーポンにつき1回のみ。';

  @override
  String cpnOnlyAt(String name) {
    return '$nameでのみ有効です。';
  }

  @override
  String get cpnCheck => 'お店がレシートを確認することがあります。';

  @override
  String get useCouponNow => '今すぐクーポンを使う';

  @override
  String scanQrCouponSub(String name) {
    return '$nameのTabetai QRコードをスキャンしてクーポンを使いましょう。';
  }

  @override
  String confirmApplyCoupon(int pct) {
    return '確認して$pct%クーポンを適用';
  }

  @override
  String cashCouponApplied(int pct) {
    return '$pct%クーポン適用済み · 新しい金額をお支払いください';
  }

  @override
  String get prfPhotoTitle => 'プロフィール写真';

  @override
  String get prfTakePhoto => '写真を撮る';

  @override
  String get prfTakePhotoSub => 'カメラを使う';

  @override
  String get prfChoosePhoto => 'ライブラリから選ぶ';

  @override
  String get prfChoosePhotoSub => '画像をアップロード';

  @override
  String get prfRemovePhoto => '写真を削除';

  @override
  String get prfFooter => 'Tabetai v1.0';

  @override
  String get rateVisitTitle => '来店を評価';

  @override
  String get rateDiscountQ => '割引は問題なく適用されましたか？';

  @override
  String get rateYes => 'はい';

  @override
  String get rateNoProblem => 'いいえ、問題がありました';

  @override
  String get rateNotNow => 'あとで';

  @override
  String get rateSend => '評価を送る';

  @override
  String get rateCommentShort => 'ひとことコメント（任意）';

  @override
  String get fixTitle => '修正したい点は？';

  @override
  String fixSub(String name) {
    return 'このレシートとメモを$nameに送ります。';
  }

  @override
  String get fixAmount => '金額が違う';

  @override
  String get fixDate => '日付が違う';

  @override
  String get fixDiscount => '割引が違う';

  @override
  String get fixOther => 'その他';

  @override
  String get fixNote => 'メモ（任意）例：レシートは¥2,400です';

  @override
  String get fixSend => '依頼を送る';

  @override
  String get rcptNoBillNote => 'レシート写真なしで入力されました。お店が確認し、必要に応じて修正できます。';

  @override
  String get pwKickerGate => '続けるには有効化してください';

  @override
  String pwSubGate(int n) {
    return '$n軒のお店を見ました。割引・スタンプ・クーポンを使い続けるにはTabetaiを有効化してください。';
  }

  @override
  String get pwAnnual => '年額';

  @override
  String get pwPerYear => '/年';

  @override
  String get pwPerMonth => '/月';

  @override
  String pwAboutMonth(int pct, String price) {
    return '月あたり約$price · $pct%お得';
  }

  @override
  String get pwCancelAny => 'いつでも解約できます';

  @override
  String get pwActivateAnnual => '年額プランを有効化';

  @override
  String get pwActivateMonthly => '月額プランを有効化';

  @override
  String get pwRenews => '自動更新されます。ストアの設定からいつでも解約できます。';

  @override
  String get fltTitle => '絞り込み';

  @override
  String get fltFood => '料理の種類 · 複数選択可';

  @override
  String get fltDistance => '距離';

  @override
  String get fltRating => '評価';

  @override
  String get fltMinDisc => '最低割引率';

  @override
  String get fltSort => '並び替え';

  @override
  String fltUnder(int km) {
    return '${km}km以内';
  }

  @override
  String fltShow(int n) {
    return '$n軒を表示';
  }

  @override
  String get sortRecommended => 'おすすめ';

  @override
  String get sortTop => '評価が高い順';

  @override
  String get fltFilter => '絞り込み';

  @override
  String get loginTitle => 'おかえりなさい';

  @override
  String get loginSub => 'ログインしてスタンプ、クーポン、節約額を確認しましょう。';

  @override
  String get loginOrEmail => 'またはメールで';

  @override
  String get loginIdLabel => 'メールアドレスまたは電話番号';

  @override
  String get loginIdHint => 'you@email.com または 090 1234 5678';

  @override
  String get loginPassHint => 'パスワード';

  @override
  String get pwShow => '表示';

  @override
  String get pwHide => '非表示';

  @override
  String get loginNew => 'Tabetaiは初めてですか？';

  @override
  String get loginCreate => 'アカウントを作成';

  @override
  String get errLoginId => '有効なメールアドレスまたは携帯電話番号を入力してください';

  @override
  String get errLoginPass => 'パスワードを入力してください';

  @override
  String get socGoogle => 'Google';

  @override
  String get socApple => 'Apple';

  @override
  String get suSub => '1分で完了。最初のお店からお得に始めましょう。';

  @override
  String get suName => 'お名前';

  @override
  String get suEmail => 'メールアドレス';

  @override
  String get suPass => 'パスワード';

  @override
  String get suPassHint => '8文字以上・大文字・記号を含む';

  @override
  String get errName => 'お名前を入力してください';

  @override
  String get errEmail => '有効なメールアドレスを入力してください';

  @override
  String get errPass => '8文字以上で、大文字と記号を含めてください';

  @override
  String get errTerms => '利用規約とプライバシーポリシーに同意してください';

  @override
  String get suAgree => '**利用規約**に同意し、**プライバシーポリシー**を読みました';

  @override
  String get suTips => '割引のヒントやお得情報を受け取る（任意）';

  @override
  String get locGps => 'GPS';

  @override
  String get locOr => 'または市区町村・都道府県を検索';

  @override
  String get locSearchEg => '例：秋田、京都、北海道';

  @override
  String get alDiscSub => '気になるお店が今日割引のとき';

  @override
  String get alCouponSub => 'クーポンが使えるとき、または期限が近いとき';

  @override
  String get alRate => '来店を評価';

  @override
  String get alRateSub => '来店後にお知らせし、評価を正直に保ちます';

  @override
  String get alNote => 'いつでも設定から変更できます。';

  @override
  String get legalTermsTitle => '利用規約';

  @override
  String get legalPrivacyTitle => 'プライバシーポリシー';

  @override
  String get legalUpdated => '最終更新日：2026年11月1日';

  @override
  String get tu1h => 'Tabetaiのご利用';

  @override
  String get tu1b =>
      'スタンプ、クーポン、バッジを集めるにはアカウントが必要です。ログイン情報は他人に教えず、正確な情報をご登録ください。';

  @override
  String get tu2h => '割引とスタンプ';

  @override
  String get tu2b =>
      '割引は、お店のQRコードをスキャンし、ライブカメラでお会計を撮影した後にのみ適用されます。実際の来店ごとにスタンプが1つ貯まります。同じお店で4スタンプ貯めると、30日間有効の25%クーポンがもらえます。';

  @override
  String get tu3h => '公正な利用';

  @override
  String get tu3b =>
      '偽の会計書、加工した写真、コピーしたコードは禁止です。確認の結果、割引の取り消しやアカウントの停止を行うことがあります。';

  @override
  String get tu4h => '金額の訂正';

  @override
  String get tu4b => '金額が違う場合は、レシートをもとにお店へ修正を依頼してください。確認が必要なレシートは分かりやすく表示されます。';

  @override
  String get tu5h => '評価';

  @override
  String get tu5b => '本物のレシートがあるお客様のみ、来店ごとに1回、14日以内にお店を評価できます。';

  @override
  String get tu6h => 'アカウントの削除';

  @override
  String get tu6b => 'アカウントは設定からいつでも削除できます。スタンプ、クーポン、バッジはすべて削除されます。';

  @override
  String get pp1h => '収集する情報';

  @override
  String get pp1b => 'お名前とメールアドレス、送信した来店とお会計、評価、そして許可した場合は位置情報です。';

  @override
  String get pp2h => '利用目的';

  @override
  String get pp2b => '割引の適用、スタンプの集計、近くのお店の表示、オンにした通知の送信のために使います。';

  @override
  String get pp3h => 'お店に見える情報';

  @override
  String get pp3b => 'お店には、お名前（名）と、そのお店への来店の詳細のみが表示されます。それ以外は表示されません。';

  @override
  String get pp4h => '位置情報';

  @override
  String get pp4b => '近くのお店の表示にのみ使います。いつでもオフにできます。';

  @override
  String get pp5h => 'お客様の選択';

  @override
  String get pp5b => '通知の変更、データの削除、アカウントの停止は設定から行えます。';

  @override
  String get dc2Sub => '週に2日、それぞれ別の割引を選べます。変更は2か月ごとにでき、変更は必ず月の1日から始まります。';

  @override
  String get dc2Current => '現在の割引';

  @override
  String dc2Since(String date) {
    return '$dateから適用中';
  }

  @override
  String get dc2NextTitle => '次の変更';

  @override
  String dc2NextMsg(String date, String when, String last) {
    return '**$date**から変更できます（$when）。**$last**まで予約できます。';
  }

  @override
  String get dc2WhenToday => '今日';

  @override
  String get dc2WhenTomorrow => '明日';

  @override
  String dc2WhenDays(int n) {
    return 'あと$n日';
  }

  @override
  String get dc2Change => '割引を変更';

  @override
  String get dc2How => '変更のしくみ';

  @override
  String get dc2Applied => '適用開始';

  @override
  String get dc2NextCol => '次の変更';

  @override
  String get dc2LockedCol => '変更不可の期限';

  @override
  String get dc2Chart => '曜日別の来店数';

  @override
  String get dc2Last30 => '直近30日';

  @override
  String get dc2New => '新しい割引';

  @override
  String dc2Starts(String date) {
    return '$date開始';
  }

  @override
  String dc2Day(int n) {
    return '$n日目';
  }

  @override
  String dc2Preview(int a, String da, int b, String db, String date) {
    return '$dateから、お客様には**$daは$a%、$dbは$b%**と表示されます。';
  }

  @override
  String dc2Lock(String date, String until) {
    return '$date以降、$untilまで再度変更できません。';
  }

  @override
  String get dc2Review => '変更を確認';

  @override
  String get dc2SheetTitle => 'この変更を予約しますか？';

  @override
  String dc2Chk1(String date) {
    return '$dateに開始';
  }

  @override
  String dc2Chk2(String date) {
    return '$dateまで編集・取り消しできます';
  }

  @override
  String dc2Chk3(String date, String until) {
    return '$dateから$untilまで変更不可';
  }

  @override
  String get dc2Scheduled => '予約中の変更';

  @override
  String dc2SchedMsg(String last, String date, String until) {
    return '$lastまで編集・取り消しできます。$date以降は$untilまで割引を変更できません。';
  }

  @override
  String get dc2CancelChange => '変更を取り消す';

  @override
  String get dc2Edit => '編集';

  @override
  String get dc2Cancelled => '予約した変更を取り消しました';

  @override
  String get apTitle => 'レストラン申し込み';

  @override
  String get apContinue => '続ける';

  @override
  String get apSubmit => '申し込みを送信';

  @override
  String get apS1 => 'アカウント';

  @override
  String get apS2 => 'レストラン';

  @override
  String get apS3 => '所在地';

  @override
  String get apS4 => '営業時間と割引';

  @override
  String get apS5 => '写真';

  @override
  String get apS6 => '所有者確認';

  @override
  String get apS7 => '確認';

  @override
  String get apAccTitle => 'アカウントを作成';

  @override
  String get apAccSub => 'あなたがアカウントのオーナーになります。マネージャーやスタッフは後で追加できます。';

  @override
  String get apOrCont => 'または次で続ける';

  @override
  String get apRestTitle => 'お店について教えてください';

  @override
  String get apRestSub => 'Tabetaiのお店ページでお客様に表示されます。';

  @override
  String get apName => '店名';

  @override
  String get apNameHint => '一蘭 ラーメン';

  @override
  String get apCuisine => '料理ジャンル';

  @override
  String get apUpTo3 => '（最大3つ）';

  @override
  String get apPrice => '価格帯';

  @override
  String get apPrice1 => '1人 1,500円まで';

  @override
  String get apPrice2 => '1人 1,500円〜4,000円';

  @override
  String get apPrice3 => '1人 4,000円以上';

  @override
  String get apShopPhone => 'お店の電話番号';

  @override
  String get apWeb => 'ウェブサイトまたはInstagram';

  @override
  String get apOptional => '（任意）';

  @override
  String get apWebHint => 'instagram.com/お店のアカウント';

  @override
  String get apDesc => 'ひとこと紹介';

  @override
  String get apDescHint => 'お店の魅力を教えてください';

  @override
  String get apErrName => '店名を入力してください';

  @override
  String get apErrCuisine => '料理ジャンルを1つ以上選んでください';

  @override
  String get apLocTitle => 'お店はどこですか？';

  @override
  String get apLocSub => 'お客様はこの住所とピンでお店を探し、チェックインします。';

  @override
  String get apUseLoc => '現在地を使う';

  @override
  String get apBest => '今お店にいる場合におすすめ';

  @override
  String get apOrFind => 'または住所を入力';

  @override
  String get apPostal => '郵便番号';

  @override
  String get apPostalHelp => '7桁を入力すると、残りを自動で入力します。';

  @override
  String get apAddress => '住所';

  @override
  String get apPref => '都道府県';

  @override
  String get apCity => '市区町村';

  @override
  String get apStreet => '番地';

  @override
  String get apBuilding => '建物名・階・部屋番号';

  @override
  String get apStation => '最寄り駅';

  @override
  String get apConfirmPin => 'ピンの確認';

  @override
  String get apPinEmpty => '住所を入力するとピンが表示されます';

  @override
  String get apPinAt => 'ピンはお店の入口にあります';

  @override
  String get apErrAddr => '住所を入力してください';

  @override
  String get apErrPin => 'ピンがお店の入口にあることを確認してください';

  @override
  String get apHoursTitle => '営業時間と割引';

  @override
  String get apHoursSub => '営業時間と、Tabetai割引を行う2日を選びます。';

  @override
  String get apOpenHours => '営業時間';

  @override
  String get apCopyMon => '月曜を全日にコピー';

  @override
  String get apTo => '〜';

  @override
  String get apYourDisc => 'Tabetaiの割引';

  @override
  String get apDiscSub => '週にちょうど2日を選びます。それぞれの日に別の割引を設定できます。';

  @override
  String get apDiscInfo => '割引は承認後の**翌月1日**から始まり、2か月ごとに変更できます。';

  @override
  String get apDiscAck => '割引は2か月ごと、1日からしか変更できないことを理解しました';

  @override
  String get apFree => '**参加は無料。**売上の手数料はありません。料理は6品まで無料で追加できます。';

  @override
  String get apErrAck => '割引のルールを理解したことを確認してください';

  @override
  String get apPhotoTitle => '写真を追加';

  @override
  String get apPhotoSub => 'メイン写真は、お店ページでお客様が最初に見る写真です。';

  @override
  String get apHero => 'メイン写真';

  @override
  String get apRequired => '必須';

  @override
  String get apAddHero => 'メイン写真を追加';

  @override
  String get apHeroHint => '横向き、1200 × 675 px 以上';

  @override
  String get apTip1 => '明るく、ピントが合った横向きの写真';

  @override
  String get apTip2 => '料理や店内を写す';

  @override
  String get apTip3 => '文字・ロゴ・人物の顔のアップは避ける';

  @override
  String get apLogo => 'ロゴ';

  @override
  String get apOptionalCap => '任意';

  @override
  String get apLogoHint => '正方形の画像。店名の横に表示されます。';

  @override
  String get apMore => 'その他の写真';

  @override
  String get apMoreCap => '任意・最大4枚';

  @override
  String get apHowSee => 'お客様への見え方';

  @override
  String get apYourRest => 'お店の名前';

  @override
  String get apYourAddr => 'お店の住所';

  @override
  String get apErrHero => 'メイン写真を追加してください';

  @override
  String get apOwnTitle => '所有者の確認';

  @override
  String get apOwnSub => 'お客様が安心できるよう、すべてのお店を確認しています。';

  @override
  String get apBadgeTitle => '認証済みオーナー';

  @override
  String get apBadgeSub => '承認されたお店のページにこのバッジが付きます。';

  @override
  String get apRole => 'あなたの役割';

  @override
  String get apBiz => '登録している事業者名';

  @override
  String get apBizHint => '株式会社一蘭';

  @override
  String get apCorp => '法人番号';

  @override
  String get apCorpHint => '13桁';

  @override
  String get apProof => '所有を証明する書類';

  @override
  String get apUpload => '書類をアップロード';

  @override
  String get apUploadSub => '営業許可証または事業登録書類 · JPGまたはPNG';

  @override
  String get apProofNote => 'お店の確認のみに使い、お客様には表示されません。';

  @override
  String get apOwnConfirm => 'このお店の所有者である、または代理で手続きする権限があることを確認します';

  @override
  String get apRevTitle => '確認して送信';

  @override
  String get apRevSub => '内容を確認してください。送信前にいつでも修正できます。';

  @override
  String get apAccount => 'アカウント';

  @override
  String get apRestaurant => 'レストラン';

  @override
  String get apLocation => '所在地';

  @override
  String get apOwnership => '所有者確認';

  @override
  String get apRowName => '名前';

  @override
  String get apRowEmail => 'メール';

  @override
  String get apRowPhone => '電話';

  @override
  String get apRowCuisine => 'ジャンル';

  @override
  String get apRowPrice => '価格帯';

  @override
  String get apRowAddress => '住所';

  @override
  String get apRowPostal => '郵便番号';

  @override
  String get apRowPin => 'ピン';

  @override
  String get apPinOk => '確認済み';

  @override
  String get apPinNo => '未確認';

  @override
  String get apRowRole => '役割';

  @override
  String get apRowBiz => '事業者';

  @override
  String get apRowDoc => '書類';

  @override
  String get apDocAdded => '追加済み';

  @override
  String get apAgreements => '同意事項';

  @override
  String get apAg1 => '入力した情報が正確であることを確認します';

  @override
  String get apAg2 => '**利用規約**に同意します';

  @override
  String get apAg3 => '**プライバシーポリシー**を読みました';

  @override
  String get apAg4 => '**レストランパートナー規約**に同意し、選んだ日に割引を提供します';

  @override
  String get apAg5 => 'ヒントやお知らせを受け取る（任意）';

  @override
  String get apErrAgree => '必須の同意事項すべてに同意してください';

  @override
  String get apStatusTitle => '申し込みの状況';

  @override
  String get apReceived => '申し込みを受け付けました';

  @override
  String apThanks(String name) {
    return '$nameさん、ありがとうございます。結果が決まりましたらメールでお知らせします。';
  }

  @override
  String get apRef => '受付番号';

  @override
  String get apRefSub => 'お問い合わせの際にお使いください';

  @override
  String get apNext => '今後の流れ';

  @override
  String get apN1 => '申し込み送信済み';

  @override
  String get apN2 => '審査中';

  @override
  String get apN2s => '情報と書類を確認します · 1〜3営業日';

  @override
  String get apN3 => '承認';

  @override
  String get apN3s => 'メールが届き、ログインできます';

  @override
  String get apN4 => '公開';

  @override
  String get apN4s => 'お客様がTabetaiでお店を見つけられます';

  @override
  String get apOwnPending => '確認中です。書類を確認でき次第、バッジが付きます。';

  @override
  String get apPreviewT => 'ページのプレビュー';

  @override
  String get apIntroSub => 'Tabetaiで席を埋めているお店の仲間に加わりましょう。';

  @override
  String get apStat1 => 'で参加';

  @override
  String get apStat2 => '手数料';

  @override
  String get apStat3 => '割引日';

  @override
  String get apWhy => 'Tabetaiが選ばれる理由';

  @override
  String get ai1t => '空いている日を埋める';

  @override
  String get ai1b => '平日を2日選び、それぞれ割引を設定。お店が必要な日にお客様が来ます。';

  @override
  String get ai2t => '参加無料、手数料なし';

  @override
  String get ai2b => '参加は無料。売上は100%お店のものです。お客様ごと・注文ごとの手数料もありません。';

  @override
  String get ai3t => '来店客を常連に';

  @override
  String get ai3b => 'スタンプカードと25%クーポンで、また来る理由をお客様に。';

  @override
  String get ai4t => '本物のお客様だけ';

  @override
  String get ai4b => 'お客様はQRをスキャンし、その場でお会計を撮影。偽の来店もトラブルもありません。';

  @override
  String get ai5t => 'シンプルなダッシュボード';

  @override
  String get ai5b => '来店・売上・レビューを確認し、金額の訂正や月次レポートの出力もできます。';

  @override
  String get apApplyNow => '今すぐ無料で申し込む';

  @override
  String get apNoPay => 'お支払い情報は不要です';

  @override
  String get oiHero => '空いている日に、もっとお客様を。手数料は0円。';

  @override
  String get oiSub => 'Tabetaiで席を埋めているお店の仲間になりましょう。';

  @override
  String get oiS1 => '加入料';

  @override
  String get oiS2 => '手数料';

  @override
  String get oiS3 => '割引の日';

  @override
  String get oiWhy => 'Tabetaiが選ばれる理由';

  @override
  String get oiC1T => '空いている日を埋める';

  @override
  String get oiC1B => '平日を2日選んで、それぞれ割引を設定。お店が一番ほしい日にお客様が来ます。';

  @override
  String get oiC2T => '無料で参加、手数料なし';

  @override
  String get oiC2B => '参加は無料。売上は100%お店のもの。お客様ごと・注文ごとの手数料もありません。';

  @override
  String get oiC3T => '来店をリピーターに';

  @override
  String get oiC3B => 'スタンプカードと25%クーポンで、またお店に来てもらえます。';

  @override
  String get oiC4T => '本物のお客様だけ';

  @override
  String get oiC4B => 'お客様はQRをスキャンして、その場でレシートを撮影。偽の来店もトラブルもありません。';

  @override
  String get oiApply => '今すぐ無料で申し込む';

  @override
  String get oiNote => 'お支払い情報は不要です';

  @override
  String get stsTitle => '申し込みの状況';

  @override
  String get stsReceived => '申し込みを受け付けました';

  @override
  String get stsThanks => 'ありがとうございます。結果が出たらメールでお知らせします。';

  @override
  String get stsRef => '受付番号';

  @override
  String get stsKeep => 'お問い合わせの際にお伝えください';

  @override
  String get stsNext => '今後の流れ';

  @override
  String get stsSent => '申し込み完了';

  @override
  String get stsReview => '審査中';

  @override
  String get stsReviewSub => '詳細と書類を確認します · 1〜3営業日';

  @override
  String get stsApproved => '承認';

  @override
  String get stsApprovedSub => 'メールが届き、ログインできます';

  @override
  String get stsLive => '公開';

  @override
  String get stsLiveSub => 'お客様がTabetaiでお店を見つけられます';

  @override
  String get stsOwnership => 'オーナー確認';

  @override
  String get stsVerified => '確認済みオーナー';

  @override
  String get stsVerifiedSub => '確認中。書類の確認後にバッジが付きます。';

  @override
  String get stsPreview => 'ページのプレビュー';

  @override
  String get txToday => '今日';

  @override
  String get txYesterday => '昨日';

  @override
  String get txCorrected => '修正済み';

  @override
  String get txPaid2 => 'お客様のお支払い';

  @override
  String txBillSub(String bill, String pct, String disc) {
    return '会計 $bill − $pct%（$disc）';
  }

  @override
  String get txBillPhoto => 'レシートの写真';

  @override
  String get txBillTyped => '手入力（レシートなし）';

  @override
  String get txStampGiven => '付与済み';

  @override
  String get txStampNot => 'なし';

  @override
  String get txManualNote => 'お客様がレシートを持っていなかったため、金額は手入力されました。';

  @override
  String txCorrNote(String amount) {
    return 'お客様から修正の依頼があり、会計は$amountだったとのことです。';
  }

  @override
  String get txBillPhotoTitle => 'レシートの写真';

  @override
  String get txBillGone => '写真はもう利用できません。';

  @override
  String txHCreated(String when) {
    return 'お客様が作成 · $when';
  }

  @override
  String txHAsked(String when) {
    return 'お客様が修正を依頼 · $when';
  }

  @override
  String txHEdited(String from, String to, String when) {
    return 'お店が金額を修正：$from → $to · $when';
  }

  @override
  String txHConfirmed(String when) {
    return 'お店が金額を確認 · $when';
  }

  @override
  String txHCancelled(String when) {
    return 'お店が取り消し · $when';
  }

  @override
  String get txCancel => '取引を取り消す';

  @override
  String get eaTitle => '金額を修正';

  @override
  String eaSub(String ref, String name, String bill) {
    return '$ref · $name。現在の会計 $bill。';
  }

  @override
  String get eaTotal => '正しい会計金額（¥）';

  @override
  String eaDisc(String pct, String amount) {
    return '割引 $pct% = −$amount';
  }

  @override
  String eaPays(String amount) {
    return 'お客様のお支払い $amount';
  }

  @override
  String get eaReason => '理由';

  @override
  String get eaR1 => 'お客様が金額を間違えた';

  @override
  String get eaR2 => '別の金額を請求した';

  @override
  String get eaOther => 'その他';

  @override
  String get eaNote => 'お客様へのメモ（任意）';

  @override
  String get eaNoteHint => '短い説明';

  @override
  String get eaInfo => 'お客様に通知され、新しい金額が表示されます。';

  @override
  String get eaCancel => 'キャンセル';

  @override
  String get eaSave => '修正を保存';

  @override
  String get eaNoteNeeded => '「その他」は短いメモを入力してください。';

  @override
  String get ccTitle => 'この取引を取り消しますか？';

  @override
  String ccSub(String ref, String name, String amount) {
    return '$ref · $name · $amount。割引とスタンプはお客様のアカウントから削除され、お客様に通知されます。';
  }

  @override
  String get ccR1 => 'お店違い';

  @override
  String get ccR2 => '二重登録';

  @override
  String get ccR3 => '当店のお客様ではない';

  @override
  String get ccKeep => '取り消さない';

  @override
  String get ccGo => '取引を取り消す';

  @override
  String get ovVsBefore => '前回比';

  @override
  String get ovStamps => 'スタンプとクーポン';

  @override
  String get ovLast30 => '過去30日';

  @override
  String get ovStampsGiven => 'スタンプ付与';

  @override
  String get ovCouponsIssued => 'クーポン発行';

  @override
  String get ovCouponsUsed => 'クーポン利用';

  @override
  String ovNear(String n) {
    return '$n人のお客様があと1スタンプで25%クーポンです。';
  }

  @override
  String get ovTodayVisits => '今日の来店';

  @override
  String ovSoFar(String n) {
    return 'これまで$n件';
  }

  @override
  String get ovCoupon => 'クーポン';

  @override
  String get ovCheck => '確認';

  @override
  String get ovAfter => '割引後';

  @override
  String ovBill(String amount) {
    return '会計 $amount';
  }

  @override
  String get qrSheetTitle => 'お店のQRコード';

  @override
  String get qrSheetSub => 'お客様はスキャンして来店を始めます。';

  @override
  String get qrSaveImage => '画像を保存';

  @override
  String get rdLogoutQ => 'ログアウトしますか？';

  @override
  String get rdLogoutSub => 'ダッシュボードを使うには、もう一度サインインが必要です。';

  @override
  String get mnSub => 'お客様がお店のページで見る料理です。';

  @override
  String get mnFreePlan => '無料プラン';

  @override
  String mnLeft(String n) {
    return '無料の料理はあと$n品です。';
  }

  @override
  String mnLeftMany(String n) {
    return '無料の料理はあと$n品です。';
  }

  @override
  String get mnFull => '無料の料理をすべて使いました。';

  @override
  String get mnPremiumPlan => 'プレミアムプラン';

  @override
  String mnNoLimit(String n) {
    return '$n品 · 上限なし';
  }

  @override
  String get dsAddPhoto => '写真を追加';

  @override
  String get dsNameHint => '味噌ラーメン';

  @override
  String get dsCategory => 'カテゴリ';

  @override
  String get dsDescHint => 'お客様が読む短い説明';

  @override
  String get dsPriceHint => '1000';

  @override
  String get dsSave => '料理を保存';

  @override
  String get dsRemove => '削除';

  @override
  String get dsDescLabel => '説明';

  @override
  String get dsName2 => '料理名';

  @override
  String get upTitle => 'メニュー数が無制限';

  @override
  String get upSub => '無料プランは6品まで。アップグレードすると好きなだけ追加できます。';

  @override
  String get upChk1 => 'メニュー数が無制限';

  @override
  String get upChk2 => 'いつでも解約OK';

  @override
  String get upAnnual => '年払い';

  @override
  String get upAnnualSub => '年に1回のお支払い';

  @override
  String get upMonthly => '月払い';

  @override
  String get upMonthlySub => '毎月のお支払い';

  @override
  String get upPerYear => '年';

  @override
  String get upPerMonth => '月';

  @override
  String get upFree2 => '2か月分無料';

  @override
  String upBtn(String price) {
    return 'アップグレード · $price / 年';
  }

  @override
  String upBtnM(String price) {
    return 'アップグレード · $price / 月';
  }

  @override
  String get stInfo =>
      '**オーナー**はプランと割引を管理。**マネージャー**は取引の修正とメニュー編集。**スタッフ**は取引の閲覧のみ。';

  @override
  String get stYou => 'あなた';

  @override
  String get stOwner => 'オーナー';

  @override
  String get stInviteTitle => 'スタッフを招待';

  @override
  String get stEmail => 'メールアドレス';

  @override
  String get stEmailHint => 'name@email.com';

  @override
  String get stRole => '役割';

  @override
  String get stSend => '招待を送る';

  @override
  String stRemoveQ(String name) {
    return '$nameを削除しますか？';
  }

  @override
  String get stRemoveSub => 'ダッシュボードにアクセスできなくなります。';

  @override
  String get stInvitedName => '招待済み';

  @override
  String get rvSub => '来店が確認されたお客様だけが評価できます。';

  @override
  String rvVerifiedRatings(String n) {
    return '確認済み評価 $n件';
  }

  @override
  String get rvRecent => '最近のレビュー';

  @override
  String get rvVerified => '来店確認済み';

  @override
  String get rvYourReply => 'お店の返信';

  @override
  String get rvReply => '返信';

  @override
  String get rvReport => '報告';

  @override
  String rvReplyTo(String name) {
    return '$nameさんに返信';
  }

  @override
  String get rvReplySub => '返信は1回だけです。短く、親しみやすく。';

  @override
  String get rvSendReply => '返信を送る';

  @override
  String get rvAgo0 => '今日';

  @override
  String rvAgoDays(String n) {
    return '$n日前';
  }

  @override
  String get rvAgoDay => '1日前';

  @override
  String get rvAgoWeek => '1週間前';

  @override
  String rvAgoWeeks(String n) {
    return '$n週間前';
  }

  @override
  String rvAgoMonths(String n) {
    return '$nか月前';
  }

  @override
  String get pmStarted => '開始日';

  @override
  String get pmRenewsMonthly => '毎月の更新日';

  @override
  String get pmRenewsYearly => '毎年の更新日';

  @override
  String get pmPrice => '料金';

  @override
  String pmPerMonth(String price) {
    return '$price / 月';
  }

  @override
  String pmPerYear(String price) {
    return '$price / 年';
  }

  @override
  String get pmMonthlyPlan => '月額プラン';

  @override
  String get pmYearlyPlan => '年額プラン';

  @override
  String get pmGetUnlimited => 'メニューを無制限にする';

  @override
  String get pfVerifiedOwner => '確認済みオーナー';

  @override
  String get pfCustomHours => '日によって異なる';

  @override
  String get pfAbout => 'お店について';

  @override
  String get pfSave => '変更を保存';

  @override
  String get owsNotif => '通知';

  @override
  String get owsVisits => '新しい来店';

  @override
  String get owsVisitsSub => 'お客様が割引を利用したとき';

  @override
  String get owsReceipts => '確認が必要な会計';

  @override
  String get owsReceiptsSub => '来店の確認が必要なとき';

  @override
  String get owsReviews => '新しいレビュー';

  @override
  String get owsReviewsSub => 'お客様が評価したとき';

  @override
  String get owsReminders => '割引のお知らせ';

  @override
  String get owsRemindersSub => '予約した変更が始まる前';

  @override
  String get owsLanguage => '言語';

  @override
  String get owsAccount => 'アカウント';

  @override
  String get owsChangePw => 'パスワードを変更';

  @override
  String owsPwSent(String email) {
    return '$email にリセット用リンクを送りました。';
  }

  @override
  String get owsPwNone => 'このアカウントにはメールがありません。';

  @override
  String get owsDeleteQ => 'アカウントを削除しますか？';

  @override
  String get owsDeleteSub => 'お店のページ、メニュー、レビューが削除されます。元に戻せません。';

  @override
  String get owsKeep => '削除しない';

  @override
  String get owsDelete => '削除';

  @override
  String get ohTitle => 'ヘルプセンター';

  @override
  String get ohStill => '解決しない場合は、お問い合わせください';

  @override
  String get ohQ1 => '割引のしくみは？';

  @override
  String get ohA1 =>
      'お客様は、あなたが選んだ2日間に割引を受けられます。お店でスタンプを4つ集めると、30日間いつでも使える25%クーポンがもらえます。';

  @override
  String get ohQ2 => '割引を変更できないのはなぜ？';

  @override
  String get ohA2 => '変更は2か月に1回で、必ず1日から始まります。始まる前日までは編集や取り消しができます。';

  @override
  String get ohQ3 => '間違った取引を直すには？';

  @override
  String get ohA3 =>
      '取引を開いて「取り消し」を選び、理由を選びます。お客様に通知されます。金額は会計から取得されるため編集できません。';

  @override
  String get ohQ4 => 'メニューは何品まで追加できる？';

  @override
  String get ohA4 => '無料プランは6品までです。無制限にするには月額または年額プランが必要です。';

  @override
  String get ohQ5 => 'お客様が違うお店を選んでしまったら？';

  @override
  String get ohA5 => '理由「お店を間違えた」で取引を取り消してください。お客様に通知され、もう一度スキャンできます。';

  @override
  String get ohQ6 => 'QRコードはどこ？';

  @override
  String get ohA6 => 'メニューを開いて「QRコード」をタップします。保存したり、カウンター用ポスターを印刷できます。';

  @override
  String get ocTitle => 'お問い合わせ';

  @override
  String get ocAbout => '内容を選んでください';

  @override
  String get ocQuestion => '質問';

  @override
  String get ocProblem => '問題を報告';

  @override
  String get ocSuggestion => 'ご提案';

  @override
  String get ocMessage => 'メッセージ';

  @override
  String get ocHint => 'メッセージを入力';

  @override
  String get ocSend => '送信';

  @override
  String ocSent(String ref) {
    return '送信しました。受付番号 $ref。';
  }

  @override
  String get olUpdated => '最終更新日 2026年11月1日';

  @override
  String get olPartnerTitle => '加盟店パートナー規約';

  @override
  String get olPrivacyTitle => 'プライバシーポリシー';

  @override
  String get olTermsTitle => '利用規約';

  @override
  String get olPr1h => '収集する情報';

  @override
  String get olPr1 => 'お店の情報、メニュー、スタッフアカウント、お客様があなたのお店で行った来店・レシート・評価。';

  @override
  String get olPr2h => '利用目的';

  @override
  String get olPr2 => '割引、スタンプ、クーポン、評価の運用、来店の確認、ダッシュボードやレポートの表示のため。';

  @override
  String get olPr3h => 'お客様に見える情報';

  @override
  String get olPr3 =>
      'お客様にはお店の公開ページ、メニュー、評価が表示されます。あなたに表示されるのはお客様のイニシャルと来店情報のみです。';

  @override
  String get olPr4h => '共有';

  @override
  String get olPr4 =>
      'データを販売することはありません。Tabetaiの運営を支援する事業者と、法令で求められる場合にのみ共有します。';

  @override
  String get olPr5h => '選択できること';

  @override
  String get olPr5 => '設定またはお問い合わせから、プロフィールの編集、データの書き出し、アカウント削除の依頼ができます。';

  @override
  String get olT1h => 'Tabetaiのご利用';

  @override
  String get olT1 => 'お店を代表する権限があること、提供する情報が正確であることを確認していただきます。';

  @override
  String get olT2h => '割引とクーポン';

  @override
  String get olT2 => '選んだ日に公開した割引を必ず提供してください。割引の変更は2か月に1回で、1日から始まります。';

  @override
  String get olT3h => 'プラン';

  @override
  String get olT3 => '無料プランはメニュー6品まで、手数料はありません。無制限にするには月額または年額プランが必要です。';

  @override
  String get olT4h => '取引';

  @override
  String get olT4 =>
      '間違っている取引は取り消せます。金額はお客様の会計から取得されるため編集できません。取り消しはお客様に通知されます。';

  @override
  String get olT5h => 'アカウントの終了';

  @override
  String get olT5 => 'Tabetaiはいつでも利用をやめられます。規約に違反したアカウントは停止することがあります。';

  @override
  String get olT6h => '変更';

  @override
  String get olT6 => '規約を更新することがあります。重要な変更は事前にお知らせします。';

  @override
  String get olA1h => '参加は無料';

  @override
  String get olA1 =>
      'Tabetaiへの参加は無料で、売上の手数料もありません。無料プランはメニュー6品まで。無制限にするには有料プランが必要です。';

  @override
  String get olA2h => 'あなたの割引';

  @override
  String get olA2 =>
      '週に2日、それぞれ15%・18%・20%・22%・25%から選びます。その日に有効な来店を示したお客様全員に提供してください。';

  @override
  String get olA3h => '割引の変更';

  @override
  String get olA3 => '割引は2か月に1回変更でき、必ず1日から始まります。割引日に合わせて来店を計画するお客様を守るためです。';

  @override
  String get olA4h => 'スタンプとクーポン';

  @override
  String get olA4 =>
      'お店でスタンプを4つ集めると、30日間いつでも使える25%クーポンがもらえます。クーポンの来店ではスタンプは付かず、毎日の割引とは併用できません。';

  @override
  String get olA5h => '正確な情報';

  @override
  String get olA5 =>
      '住所、営業時間、メニュー、写真は正確で、あなた自身のものである必要があります。誤解を招く内容は削除することがあります。';

  @override
  String get olA6h => '所有権';

  @override
  String get olA6 => 'お店の所有者または代理権があることを確認していただきます。追加書類をお願いすることがあります。';

  @override
  String get olA7h => '契約の終了';

  @override
  String get olA7 => 'どちらからもいつでも終了できます。進行中の来店とクーポンは30日間引き続き対応してください。';

  @override
  String get rpExport => 'PDFで出力';

  @override
  String rpPeriod(String from, String to) {
    return '$from - $to';
  }

  @override
  String get rpInProgress => '（月の途中）';

  @override
  String get rpCustomers => 'お客様';

  @override
  String get rpRevenue => 'Tabetai経由の売上';

  @override
  String get rpDiscountGiven => '割引額';

  @override
  String get rpAvgBill => '平均会計';

  @override
  String get rpPerWeek => '週ごとの来店';

  @override
  String rpBillTotal(String amount) {
    return '会計合計 $amount';
  }

  @override
  String rpWk(String n) {
    return '第$n週';
  }

  @override
  String get rpByWeekday => '曜日ごとの来店';

  @override
  String get rpDiscountDay => '割引日';

  @override
  String get rpOtherDay => 'その他の日';

  @override
  String get rpNew => '新規';

  @override
  String get rpReturning => 'リピート';

  @override
  String get rpReturnRate => 'リピート率';

  @override
  String get rpStampsCoupons => 'スタンプとクーポン';

  @override
  String get rpStamps => 'スタンプ付与';

  @override
  String get rpIssued => 'クーポン発行';

  @override
  String get rpUsed => 'クーポン利用';

  @override
  String get rpRatings => '評価';

  @override
  String get rpAverage => '平均';

  @override
  String get rpNewRatings => '新しい評価';

  @override
  String get rpTransactions => '取引';

  @override
  String get rpFixes => '修正';

  @override
  String get rpCorrected => '修正済み';

  @override
  String get rpCancelled => '取り消し';

  @override
  String get rpUnchanged => '変更なし';

  @override
  String get rpDiscountMonth => '今月の割引';

  @override
  String get apMinSub => 'この金額未満は割引もスタンプもありません。2日とも同じ金額です。';

  @override
  String get errNoBillTooHigh => 'レシートの写真がない場合、金額は最大10,000円です。レシートを撮影してください。';

  @override
  String get hoursLockedNote => '割引日は営業日のままです。閉める場合は先に割引を変更してください。';

  @override
  String get discOpenOnly => '割引にできるのは営業日だけです。';

  @override
  String get errDayClosed => '割引日は営業日にしてください。';

  @override
  String get suPass2 => 'パスワード（確認）';

  @override
  String get suPass2Hint => 'もう一度パスワードを入力';

  @override
  String get errPass2Empty => 'パスワードをもう一度入力してください';

  @override
  String get errPassMatch => 'パスワードが一致しません';

  @override
  String get bStart => 'はじめる';

  @override
  String get usedTodayBtn => '本日利用済み';

  @override
  String get usedTodayNote => '今日はこのお店の割引をすでに利用しました。次の割引日にまたお越しください。';

  @override
  String get oneADay => '割引は1店舗につき1日1回です。他のお店では何度でも利用できます。';

  @override
  String get faqQ7 => '1日に2回割引を使えますか？';

  @override
  String get faqA7 => '同じお店では1日1回です。他のお店では何度でも利用できます。';

  @override
  String get rdAll => '全期間';

  @override
  String get pwRule8 => '8文字以上';

  @override
  String get pwRuleCap => '大文字（A〜Z）を含める';

  @override
  String get pwRuleSym => '記号を含める（例：! ? # @ \$ %）';

  @override
  String get pwVerifyFailed =>
      'お支払いをまだ確認できていません。自動で再試行します。請求されているのに変わらない場合はサポートにご連絡ください。';

  @override
  String get rateFbTitle => 'どこが良くなかったですか？';

  @override
  String get rateFbSub => '改善のためにお聞かせください。内容はストアではなく、サポートチームに届きます。';

  @override
  String get rateFbHint => 'メッセージ';

  @override
  String get rateFbSend => '送信する';

  @override
  String get rateFbThanks => 'ありがとうございます。内容を確認します。';
}

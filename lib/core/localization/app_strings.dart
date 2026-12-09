import '../../feats/seller/data/models/product_import.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  static const LocalizationsDelegate<AppStrings> delegate =
      _AppStringsDelegate();

  static const List<Locale> supportedLocales = [Locale('ar'), Locale('en')];

  static AppStrings of(BuildContext context) {
    return Localizations.of<AppStrings>(context, AppStrings)!;
  }

  bool get isArabic => locale.languageCode == 'ar';

  String _t(String ar, String en) => isArabic ? ar : en;

  String get appTitle => _t('عرب اورا', 'Arab Aura');
  String get english => 'English';
  String get arabic => 'العربية';

  String get skip => _t('تخطي', 'Skip');
  String get startNow => _t('ابدأ الآن', 'Get started');

  String get onboarding1Start => _t('كل البراندات ..', 'All brands ..');
  String get onboarding1End => _t('في مكان واحد', 'in one place');
  String get onboarding1Subtitle => _t(
    'اكتشف آلاف المنتجات من أفضل البراندات في تجربة تسوق واحدة وسهلة',
    'Discover thousands of products from the best brands in one easy shopping experience',
  );
  String get onboarding2Start => _t('أشهر البراندات ..', 'Top brands ..');
  String get onboarding2End => _t('بين يديك', 'at your fingertips');
  String get onboarding2Subtitle => _t(
    'تسوق من أفضل العلامات التجارية العالمية والمحلية في مكان واحد',
    'Shop from the best global and local brands in one place',
  );
  String get onboarding3Start => _t('توصيل سريع ..', 'Fast delivery ..');
  String get onboarding3End => _t('لباب بيتك', 'to your door');
  String get onboarding3Subtitle => _t(
    'اطلب منتجاتك المفضلة من مختلف البراندات واستلمها بسرعة وأمان',
    'Order your favorite products from various brands and get them quickly and safely',
  );

  String get roleSelectionStart => _t('زائرنا', 'Welcome,');
  String get roleSelectionEnd => _t('الكريم!', 'dear guest!');
  String get roleSelectionSubtitle => _t(
    'استكشف الأدوار المتاحة وانضم إلينا في عرب أورا واختر ما يناسبك للبدء',
    'Explore the available roles and join us at Arab Aura. Pick what suits you to get started',
  );
  String get joinNow => _t('انضم إلينا الآن', 'Join us now');
  String get haveAccount => _t('لديك حساب بالفعل؟', 'Already have an account?');
  String get login => _t('تسجيل الدخول', 'Log in');

  String get roleMerchantTitle => _t('تاجر', 'Merchant');
  String get roleMerchantDescription => _t(
    'اعرض منتجاتك، وسَّع مبيعاتك ووصل لعملاء أكثر.',
    'Showcase your products, grow your sales and reach more customers.',
  );
  String get roleCourierTitle => _t('مندوب توصيل', 'Delivery courier');
  String get roleCourierDescription => _t(
    'انضم لفريق التوصيل وابدأ تحقيق دخل مرن مع كل طلب.',
    'Join the delivery team and earn a flexible income with every order.',
  );
  String get roleCustomerTitle => _t('مستخدم عادي', 'Regular user');
  String get roleCustomerDescription => _t(
    'تسوّق من مختلف المتاجر واستمتع بأفضل العروض.',
    'Shop from a variety of stores and enjoy the best offers.',
  );

  String get loginTitleStart => _t('مرحباً بك', 'Welcome');
  String get loginTitleEnd => _t('مجدداً', 'back');
  String get loginSubtitle => _t(
    'سجّل الدخول لمتابعة التسوق وطلب منتجاتك المفضلة',
    'Log in to keep shopping and order your favorite products',
  );
  String get email => _t('البريد الإلكتروني', 'Email');
  String get password => _t('كلمة المرور', 'Password');
  String get confirmPassword => _t('تأكيد كلمة المرور', 'Confirm password');
  String get rememberMe => _t('تذكرني', 'Remember me');
  String get forgotPassword => _t('نسيت كلمة المرور؟', 'Forgot password?');
  String get or => _t('أو', 'or');
  String get loginWithApple => _t('الدخول بحساب Apple', 'Continue with Apple');
  String get loginWithGoogle =>
      _t('الدخول بحساب Google', 'Continue with Google');
  String get noAccount => _t('ليس لديك حساب؟', "Don't have an account?");
  String get createNewAccount => _t('إنشاء حساب جديد', 'Create an account');

  String get fullName => _t('الاسم بالكامل', 'Full name');
  String get phone => _t('رقم الهاتف', 'Phone number');
  String get termsLabel => _t(
    'أوافق على الشروط والأحكام وسياسة الخصوصية',
    'I agree to the terms, conditions and privacy policy',
  );
  String get submitJoinRequest =>
      _t('إرسال طلب الانضمام', 'Submit join request');

  String get customerTitleStart => _t('إنشاء', 'Create');
  String get customerTitleEnd => _t('حساب جديد', 'a new account');
  String get customerSubtitle => _t(
    'سجّل بياناتك وابدأ التسوق من أفضل البراندات',
    'Enter your details and start shopping from the best brands',
  );
  String get createAccountButton => _t('إنشاء الحساب', 'Create account');

  String get storeName => _t('اسم المتجر / البراند', 'Store / brand name');

  String get collectorTitleStart => _t('انضم', 'Join');
  String get collectorTitleEnd => _t('كمشرف مركز تجميع', 'as a hub collector');
  String get collectorSubtitle => _t(
    'أكمل بياناتك لنراجعها ونفعّل حسابك لإدارة تجميع الشحنات',
    'Complete your details so we can review and activate your hub collector account',
  );
  String get hubArea => _t('منطقة / مركز العمل', 'Hub area');

  String get courierTitleStart => _t('انضم', 'Join');
  String get courierTitleEnd => _t('كمندوب توصيل', 'as a delivery courier');
  String get courierSubtitle => _t(
    'أكمل بياناتك ومستنداتك لنراجعها ونفعّل حسابك',
    'Complete your details and documents so we can review and activate your account',
  );
  String get nationalId => _t('الرقم القومي', 'National ID');
  String get city => _t('المدينة / المنطقة', 'City / area');
  String get vehicleType => _t('نوع المركبة', 'Vehicle type');
  String get vehicleMotorcycle => _t('دراجة نارية', 'Motorcycle');
  String get vehicleBicycle => _t('دراجة', 'Bicycle');
  String get vehicleCar => _t('سيارة', 'Car');
  String get nationalIdFront => _t('صورة البطاقة (الوجه)', 'ID card (front)');
  String get nationalIdBack => _t('صورة البطاقة (الظهر)', 'ID card (back)');
  String get personalPhoto => _t('صورة شخصية', 'Personal photo');

  String get photoRequired => _t('هذه الصورة مطلوبة', 'This photo is required');
  String get tapToAddPhoto => _t('اضغط لإضافة صورة', 'Tap to add a photo');
  String get photoPicked => _t('تم اختيار الصورة', 'Photo selected');
  String get takePhoto => _t('التقاط صورة', 'Take a photo');
  String get chooseFromGallery => _t('اختيار من المعرض', 'Choose from gallery');

  String get fieldRequired => _t('هذا الحقل مطلوب', 'This field is required');
  String get invalidEmail =>
      _t('البريد الإلكتروني غير صحيح', 'Invalid email address');
  String get invalidPhone => _t('رقم الهاتف غير صحيح', 'Invalid phone number');
  String get invalidNationalId => _t(
    'الرقم القومي يجب أن يكون 14 رقماً صحيحاً',
    'National ID must be a valid 14-digit number',
  );
  String get passwordTooShort => _t(
    'كلمة المرور يجب ألا تقل عن 8 أحرف',
    'Password must be at least 8 characters',
  );
  String get passwordsMismatch =>
      _t('كلمتا المرور غير متطابقتين', 'Passwords do not match');
  String get snackErrorTitle => _t('حدث خطأ', 'Something went wrong');
  String get snackNoInternetTitle => _t('لا يوجد اتصال', 'No connection');
  String get snackSlowTitle => _t('الاتصال بطيء', 'Slow connection');

  String get loginSuccessTitle => _t('تم تسجيل الدخول', 'Signed in');
  String get registerSuccessTitle => _t('تم إنشاء الحساب', 'Account created');
  String welcomeBackUser(String name) => name.isEmpty
      ? _t('أهلاً بعودتك', 'Welcome back')
      : _t('أهلاً بعودتك يا $name', 'Welcome back, $name');
  String welcomeNewUser(String name) => name.isEmpty
      ? _t('مرحباً بك في عرب أورا', 'Welcome to Arab Aura')
      : _t('مرحباً بك في عرب أورا يا $name', 'Welcome to Arab Aura, $name');

  String get navHome => _t('الرئيسية', 'Home');
  String get navExplore => _t('استكشف', 'Explore');
  String get navCart => _t('السلة', 'Cart');
  String get navOrders => _t('الطلبات', 'Orders');
  String get navProducts => _t('المنتجات', 'Products');
  String get navDeliveries => _t('التوصيلات', 'Deliveries');
  String get navMap => _t('الخريطة', 'Map');
  String get navWallet => _t('المحفظة', 'Wallet');
  String get navProfile => _t('حسابي', 'Profile');
  String get logout => _t('تسجيل الخروج', 'Log out');
  String get comingSoon =>
      _t('هذه الصفحة قيد التطوير', 'This page is under development');

  String get homeSearchHint => _t('ابحث عن منتج', 'Search products');
  String homeGreeting(String name) {
    if (name.isEmpty) return _t('أهلاً بك', 'Welcome');
    return _t('أهلاً يا $name', 'Hi $name');
  }

  String get homeSubtitle => _t(
    'اكتشف أحدث موضة الأزياء المصرية',
    'Discover the latest Egyptian fashion',
  );
  String get productsEmptyTitle => _t('لا توجد منتجات', 'No products found');
  String get productsEmptySubtitle => _t(
    'جرّب تغيير القسم أو كلمة البحث',
    'Try another category or search term',
  );
  String get retry => _t('إعادة المحاولة', 'Try again');
  String get outOfStock => _t('غير متوفر', 'Out of stock');
  String priceLabel(num value) {
    final text = value % 1 == 0
        ? value.toInt().toString()
        : value.toStringAsFixed(2);
    return _t('$text ج.م', 'EGP $text');
  }

  String get productInStock => _t('متوفر', 'In stock');
  String productLowStock(int count) =>
      _t('متبقي $count قطع فقط', 'Only $count left');
  String get productDescription => _t('الوصف', 'Description');
  String get productSizes => _t('المقاسات', 'Sizes');
  String get productColors => _t('الألوان', 'Colors');
  String get productMaterial => _t('الخامة', 'Material');
  String get productDetailsFailed =>
      _t('تعذر تحميل باقي التفاصيل', "Couldn't load more details");

  String get total => _t('الإجمالي', 'Total');
  String get buyNow => _t('اشتري الآن', 'Buy now');
  String get quantity => _t('الكمية', 'Quantity');
  String get sizeLabel => _t('المقاس', 'Size');
  String get colorLabel => _t('اللون', 'Color');
  String get selectionRequiredTitle =>
      _t('أكمل اختيارك', 'Complete your selection');
  String get selectSizeFirst =>
      _t('اختر المقاس أولاً', 'Please select a size first');
  String get selectColorFirst =>
      _t('اختر اللون أولاً', 'Please select a color first');

  String get addToCart => _t('أضف إلى السلة', 'Add to cart');
  String get addedToCart => _t('تمت الإضافة إلى السلة', 'Added to cart');
  String cartItemsCount(int count) {
    if (!isArabic) return count == 1 ? '1 item' : '$count items';
    if (count == 1) return 'منتج واحد';
    if (count == 2) return 'منتجان';
    return count <= 10 ? '$count منتجات' : '$count منتجاً';
  }

  String get cartEmptyTitle => _t('السلة فارغة', 'Your cart is empty');
  String get cartEmptySubtitle => _t(
    'أضف منتجات من الرئيسية لتظهر هنا',
    'Add products from Home and they will show up here',
  );
  String get cartBrowse => _t('تصفح المنتجات', 'Browse products');
  String get cartShippingNote => _t(
    'رسوم الشحن تُحسب عند إتمام الطلب',
    'Shipping is calculated at checkout',
  );

  String get checkoutTitle => _t('إتمام الشراء', 'Checkout');
  String get stepReview => _t('المراجعة', 'Review');
  String get stepAddress => _t('العنوان', 'Address');
  String get stepShipping => _t('الشحن', 'Shipping');
  String get stepConfirm => _t('التأكيد', 'Confirm');
  String get continueLabel => _t('متابعة', 'Continue');
  String get confirmOrder => _t('تأكيد الطلب', 'Place order');
  String get edit => _t('تعديل', 'Edit');

  String get reviewOrderTitle => _t('راجع طلبك', 'Review your order');
  String get shippingAddressTitle => _t('عنوان الشحن', 'Shipping address');
  String get governorate => _t('المحافظة', 'Governorate');
  String get selectGovernorate => _t('اختر المحافظة', 'Select governorate');
  String get cityHint => _t('المدينة / المنطقة', 'City / area');
  String get streetAddressHint => _t(
    'العنوان بالتفصيل (الشارع، رقم العمارة، الدور)',
    'Street address (street, building, floor)',
  );

  String get deliveryMethodTitle => _t('طريقة الشحن', 'Delivery method');
  String get shippingStandard => _t('شحن عادي', 'Standard delivery');
  String get shippingStandardEta =>
      _t('من 3 إلى 5 أيام عمل', '3 to 5 business days');
  String get shippingExpress => _t('شحن سريع', 'Express delivery');
  String get shippingExpressEta => _t('خلال 24 ساعة', 'Within 24 hours');
  String get shippingFee => _t('الشحن', 'Shipping');
  String get subtotal => _t('المجموع الفرعي', 'Subtotal');

  String get paymentMethodTitle => _t('طريقة الدفع', 'Payment method');
  String get payCod => _t('الدفع عند الاستلام', 'Cash on delivery');
  String get payCodHint => _t(
    'ادفع نقداً للمندوب عند وصول طلبك',
    'Pay the courier in cash when your order arrives',
  );
  String get payOnline => _t('الدفع الإلكتروني', 'Online payment');
  String get soon => _t('قريباً', 'Soon');

  String get confirmOrderTitle => _t('تأكيد الطلب', 'Confirm your order');
  String get orderPlacedTitle => _t('تم تأكيد طلبك!', 'Order placed!');
  String get orderPlacedSubtitle => _t(
    'سنوافيك بتحديثات الطلب أولاً بأول حتى يصل إليك',
    "We'll keep you posted until it reaches you",
  );
  String get orderNumberLabel => _t('رقم الطلب', 'Order number');
  String get continueShopping => _t('متابعة التسوق', 'Continue shopping');

  String get accountInfo => _t('معلومات الحساب', 'Account info');
  String get usernameLabel => _t('اسم المستخدم', 'Username');
  String get accountDetailsTitle => _t('تفاصيل الحساب', 'Account details');
  String get socialLinksTitle => _t('روابط التواصل', 'Social links');
  String get noSocialLinks =>
      _t('لم يتم إضافة روابط تواصل بعد', 'No social links added yet');
  String get accountIdLabel => _t('معرّف الحساب', 'Account ID');
  String get accountStatusLabel => _t('حالة الحساب', 'Account status');
  String get statusActive => _t('نشط', 'Active');
  String get statusSuspended => _t('موقوف', 'Suspended');
  String get statusPending => _t('قيد المراجعة', 'Pending');
  String get profileStatusLabel =>
      _t('اكتمال الملف الشخصي', 'Profile status');
  String get profileComplete => _t('مكتمل', 'Completed');
  String get profileIncomplete => _t('غير مكتمل', 'Incomplete');
  String get birthDateLabel => _t('تاريخ الميلاد', 'Birth date');
  String get memberSinceLabel => _t('تاريخ الانضمام', 'Member since');
  String get lastUpdatedLabel => _t('آخر تحديث', 'Last updated');
  String get signInMethodLabel => _t('طريقة التسجيل', 'Sign-in method');
  String get signInGoogle => _t('حساب Google', 'Google account');
  String get signInEmailPassword =>
      _t('البريد الإلكتروني وكلمة المرور', 'Email & password');
  String get deviceTypeLabel => _t('الجهاز النشط', 'Active device');
  String get driverLocationLabel =>
      _t('آخر موقع GPS', 'Last GPS coordinates');
  String get copiedToClipboard => _t('تم النسخ', 'Copied');
  String get settingsTitle => _t('الإعدادات', 'Settings');
  String get appearance => _t('المظهر', 'Appearance');
  String get darkMode => _t('الوضع الداكن', 'Dark mode');
  String get lightMode => _t('الوضع الفاتح', 'Light mode');
  String get languageLabel => _t('اللغة', 'Language');

  String get exploreSearchHint =>
      _t('ابحث عن قميص، جاكيت، براند...', 'Search shirts, jackets, brands...');
  String get recentSearches => _t('عمليات البحث الأخيرة', 'Recent searches');
  String get clearAll => _t('مسح الكل', 'Clear all');
  String get clearSearch => _t('مسح البحث', 'Clear search');
  String get browseAllProducts =>
      _t('تصفّح كل المنتجات', 'Browse all products');
  String searchResultsFor(String query) =>
      _t('نتائج البحث عن «$query»', 'Results for "$query"');

  String get errorNoInternet => _t(
    'تأكد من اتصالك بالإنترنت وحاول مرة أخرى',
    'Check your internet connection and try again',
  );
  String get errorTimeout => _t(
    'الاتصال بطيء والخادم لم يرد في الوقت المناسب، حاول مرة أخرى',
    'The connection is slow and the server did not respond in time. Please try again',
  );
  String get errorBadRequest => _t(
    'راجع البيانات المدخلة وحاول مرة أخرى',
    'Please check your details and try again',
  );
  String get errorUnauthorized => _t(
    'تعذر التحقق من بياناتك، راجعها وحاول مرة أخرى',
    'Authentication failed. Check your credentials and try again',
  );
  String get errorForbidden => _t(
    'ليس لديك صلاحية لتنفيذ هذا الإجراء',
    'You are not allowed to do this',
  );
  String get errorNotFound =>
      _t('لم يتم العثور على المطلوب', 'The requested item was not found');
  String get errorConflict =>
      _t('هذا الحساب مسجل بالفعل', 'This account already exists');
  String get errorTooManyRequests => _t(
    'محاولات كثيرة، انتظر قليلاً ثم حاول مرة أخرى',
    'Too many attempts. Please wait a moment and try again',
  );
  String get errorServer => _t(
    'حدثت مشكلة في الخادم، حاول لاحقاً',
    'A server problem occurred. Please try again later',
  );
  String get errorBadCertificate => _t(
    'تعذر تأمين الاتصال بالخادم، لن نكمل لحماية بياناتك',
    'We could not secure the connection, so we stopped to protect your data',
  );
  String get errorCancelled =>
      _t('تم إلغاء الطلب', 'The request was cancelled');
  String get errorParsing => _t(
    'استلمنا رداً غير متوقع من الخادم',
    'We received an unexpected response from the server',
  );
  String get errorStorage => _t(
    'تعذر حفظ جلسة الدخول بشكل آمن على جهازك',
    'We could not securely save your session on this device',
  );
  String get errorUnknown => _t(
    'حدث خطأ غير متوقع، حاول مرة أخرى',
    'An unexpected error occurred. Please try again',
  );

  String get termsRequired => _t(
    'يجب الموافقة على الشروط للمتابعة',
    'You must accept the terms to continue',
  );

  // Auth Recovery & Google
  String get forgotPasswordTitle => _t('استعادة كلمة المرور', 'Reset password');
  String get forgotPasswordSubtitle => _t(
    'اختر طريقة استلام رمز التحقق لإعادة تعيين كلمة المرور',
    'Choose how you would like to receive your verification code',
  );
  String get sendViaEmail => _t('عبر البريد الإلكتروني', 'Via Email');
  String get sendViaWhatsapp => _t('عبر واتساب', 'Via WhatsApp');
  String get emailOrPhone =>
      _t('البريد الإلكتروني أو رقم الهاتف', 'Email or phone number');
  String get sendOtp => _t('إرسال رمز التحقق', 'Send OTP');
  String get otpSentSuccess =>
      _t('تم إرسال رمز التحقق بنجاح', 'Verification code sent');
  String get verifyOtpTitle => _t('تأكيد الرمز', 'Verify code');
  String get otpCodeLabel => _t('رمز التحقق (6 أرقام)', 'OTP code (6 digits)');
  String get verifyCodeButton => _t('تحقق من الرمز', 'Verify code');
  String get newPassword => _t('كلمة المرور الجديدة', 'New password');
  String get resetPasswordButton => _t('تغيير كلمة المرور', 'Reset password');
  String get passwordResetSuccess =>
      _t('تم تحديث كلمة المرور بنجاح', 'Password reset successfully');
  String get googleContinueTitle =>
      _t('المتابعة بحساب Google', 'Continue with Google');
  String get googleContinueHint => _t(
    'أدخل بيانات حساب Google لتسجيل الدخول أو إنشاء حساب فوري',
    'Enter your Google account details to sign in instantly',
  );

  // Profile & Wallet
  String get editProfile => _t('تعديل الملف الشخصي', 'Edit profile');
  String get profileUpdated => _t('تم تحديث الملف الشخصي', 'Profile updated');
  String get saveChanges => _t('حفظ التغييرات', 'Save changes');
  String get instagramUrl =>
      _t('رابط إنستغرام (اختياري)', 'Instagram URL (optional)');
  String get facebookUrl =>
      _t('رابط فيسبوك (اختياري)', 'Facebook URL (optional)');
  String get avatarUrlHint =>
      _t('رابط الصورة الشخصية (اختياري)', 'Avatar image URL (optional)');
  String get instagramLabel => _t('إنستغرام', 'Instagram');
  String get facebookLabel => _t('فيسبوك', 'Facebook');
  String get myWallet => _t('محفظتي المالية', 'My Wallet');
  String get currentBalance => _t('الرصيد المتاح', 'Available Balance');
  String get deposit => _t('إيداع رصيد', 'Deposit');
  String get withdraw => _t('سحب رصيد', 'Withdraw');
  String get amount => _t('المبلغ (ج.م)', 'Amount (EGP)');
  String get paymentMethodLabel => _t('وسيلة الدفع', 'Payment method');
  String get referenceNumber => _t('رقم المرجع / العملية', 'Reference number');
  String get accountDetailsLabel =>
      _t('رقم الحساب / المحفظة / InstaPay', 'Account / Wallet / InstaPay');
  String get transactionsHistory => _t('سجل المعاملات', 'Transactions');
  String get noTransactions =>
      _t('لا توجد معاملات مالية بعد', 'No transactions yet');
  String get depositSuccess =>
      _t('تم الإيداع في المحفظة بنجاح', 'Deposit completed');
  String get withdrawSuccess =>
      _t('تم طلب السحب بنجاح', 'Withdrawal completed');
  String get vodafoneCash => _t('فودافون كاش', 'Vodafone Cash');
  String get instapay => _t('إنستا باي', 'InstaPay');
  String get payWallet => _t('المحفظة الرقمية', 'Digital Wallet');
  String get payWalletHint =>
      _t('ادفع مباشرة من رصيد محفظتك', 'Pay directly from your wallet balance');
  String get payVodafoneHint =>
      _t('الدفع عبر محفظة فودافون كاش', 'Pay via Vodafone Cash wallet');
  String get payCard => _t('بطاقة بنكية', 'Bank Card');
  String get payCardHint => _t('فيزا أو ماستر كارد', 'Visa or Mastercard');
  String get proceedToCheckout => _t('إتمام الشراء', 'Proceed to checkout');

  // Product Reviews & AI
  String get reviewsTitle => _t('تقييمات العملاء', 'Customer reviews');
  String get noReviewsYet =>
      _t('لا توجد تقييمات لهذا المنتج بعد', 'No reviews yet for this product');
  String get addReview => _t('أضف تقييمك', 'Write a review');
  String get reviewCommentHint => _t(
    'شاركنا تجربتك مع الخامة والمقاس...',
    'Share your experience with quality and fit...',
  );
  String get submitReview => _t('نشر التقييم', 'Submit review');
  String get reviewAdded =>
      _t('شكراً لك! تم إضافة تقييمك', 'Thanks! Your review has been added');
  String get aiStudioTitle =>
      _t('استوديو الذكاء الاصطناعي', 'AI Fashion Studio');
  String get aiInsightsButton => _t('تحليل المقاس والستايل', 'Size & Style AI');
  String get aiTryOnButton => _t('القياس الافتراضي AI', 'Virtual Try-On');
  String get aiVisualSearch =>
      _t('بحث بالصورة (ResNet-50)', 'Visual Search (ResNet-50)');
  String get aiVisualSearchHint => _t(
    'التقط صورة أو اخترها للعثور على منتجات مطابقة',
    'Take or pick a photo to find matching apparel',
  );
  String get heightCm => _t('الطول (سم)', 'Height (cm)');
  String get weightKg => _t('الوزن (كجم)', 'Weight (kg)');
  String get ageYears => _t('العمر', 'Age');
  String get skinToneLabel => _t('لون البشرة', 'Skin tone');
  String get fitPrefLabel => _t('تفضيل القَصّة', 'Fit preference');
  String get analyzeNow => _t('تحليل الآن', 'Analyze now');
  String get tryOnNow => _t('ابدأ القياس الافتراضي', 'Start Virtual Try-On');
  String get recommendedSize => _t('المقاس المقترح', 'Recommended Size');
  String get fabricCareTitle => _t('العناية بالخامة', 'Fabric care');
  String get stylingTipsTitle => _t('تنسيق الإطلالة', 'Styling tips');
  String get completeLookTitle =>
      _t('إطلالة متكاملة مقترحة', 'Complete the look');

  // Orders & Tracking
  String get noOrdersYet => _t('لا توجد طلبات حتى الآن', 'No orders yet');
  String get noOrdersSubtitle => _t(
    'ابدأ التسوق وستظهر طلباتك هنا مع التتبع المباشر',
    'Start shopping and your orders will appear here',
  );
  String get doorstepOtpLabel => _t('رمز التسليم (OTP)', 'Doorstep OTP');
  String get doorstepOtpHint => _t(
    'أعطِ هذا الرمز لمندوب التوصيل بعد معاينة الطلب',
    'Share this code with the driver after inspecting your order',
  );
  String get orderDetails => _t('تفاصيل الطلب', 'Order details');
  String get trackingTimeline => _t('مراحل التوصيل', 'Tracking timeline');
  String get trackByNumber => _t('تتبع برقم الطلب', 'Track by order number');

  // Roles
  String get roleCollectorTitle => _t('مشرف مركز تجميع', 'Hub Collector');
  String get roleCollectorDescription => _t(
    'نسّق تجميع الطلبات وأدر الشحنات داخل مراكز التجميع.',
    'Coordinate order consolidation and manage parcels inside the hubs.',
  );
  String get roleAdminTitle => _t('مدير النظام', 'Super Admin');
  String get rolePlayTitle => _t('معاينة الأدوار (Admin)', 'Admin Role-Play');

  // Seller
  String get sellerDashboard => _t('لوحة التاجر', 'Seller Studio');
  String get grossSales => _t('إجمالي المبيعات', 'Gross Sales');
  String get netSales => _t('صافي المبيعات', 'Net Sales');
  String get unitsSold => _t('القطع المباعة', 'Units Sold');
  String get conversionRate => _t('معدل التحويل', 'Conversion');
  String get addProduct => _t('إضافة منتج جديد', 'Add Product');
  String get editProduct => _t('تعديل المنتج', 'Edit Product');
  String get deleteProduct => _t('حذف المنتج', 'Delete Product');
  String get checkDuplicate => _t('فحص التكرار AI', 'Check Duplicate AI');
  String get generateSocialPost => _t('توليد بوست تسويقي AI', 'AI Social Post');
  // Bulk JSON import
  String get importJson => _t('استيراد من ملف JSON', 'Import from JSON file');
  String get importSheetTitle =>
      _t('استيراد منتجات بالجملة', 'Bulk product import');
  String get importSheetHelp => _t(
    'اختر ملف JSON فيه قائمة منتجات، وسيتم إضافتها لمتجرك وتظهر للعملاء مباشرة.',
    'Pick a JSON file with a list of products. They are added to your store and show up for customers right away.',
  );
  String get importFormatHint => _t(
    'مطلوب: titleAr, category, price. اختياري: titleEn, stock, image, descriptionAr, oldPrice, sizes, colors.',
    'Required: titleAr, category, price. Optional: titleEn, stock, image, descriptionAr, oldPrice, sizes, colors.',
  );
  String get pickJsonFile => _t('اختيار ملف JSON', 'Choose JSON file');
  String get useSampleData =>
      _t('استخدام بيانات تجريبية (60 منتج)', 'Use sample data (60 products)');
  String get fileReadError =>
      _t('تعذّر قراءة الملف', 'Could not read the file');
  String get invalidJsonFile =>
      _t('الملف ليس JSON صالحاً', 'The file is not valid JSON');
  String get noProductsInFile =>
      _t('لم يتم العثور على منتجات في الملف', 'No products found in the file');
  String get tooManyProducts => _t(
    'الحد الأقصى 500 منتج في الملف الواحد',
    'Maximum 500 products per file',
  );
  String productsFound(int n) =>
      isArabic ? 'تم العثور على $n منتج' : 'Found $n products';
  String importValidCount(int n) =>
      isArabic ? '$n جاهز للاستيراد' : '$n ready to import';
  String importDuplicateCount(int n) => isArabic
      ? '$n موجود بالفعل في متجرك وسيتم تخطيه'
      : '$n already in your store, will be skipped';
  String importInvalidCount(int n) => isArabic
      ? '$n به أخطاء وسيتم تجاهله'
      : '$n have errors and will be ignored';
  String startImport(int n) =>
      isArabic ? 'استيراد $n منتج' : 'Import $n products';
  String get importing => _t('جاري الاستيراد...', 'Importing...');
  String importProgressLabel(int done, int total) =>
      isArabic ? '$done من $total' : '$done of $total';
  String get importDone => _t('اكتمل الاستيراد', 'Import complete');
  String get importAborted => _t(
    'توقف الاستيراد (تحقق من تسجيل الدخول أو الاتصال)',
    'Import stopped (check your login or connection)',
  );
  String importCreated(int n) => isArabic ? 'تمت إضافة $n' : '$n added';
  String importSkipped(int n) => isArabic ? 'تم تخطي $n' : '$n skipped';
  String importFailed(int n) => isArabic ? 'فشل $n' : '$n failed';
  String importIssueRow(int index, ProductImportIssueReason reason) {
    final why = switch (reason) {
      ProductImportIssueReason.notAnObject => _t('ليس كائناً', 'not an object'),
      ProductImportIssueReason.missingTitle => _t(
        'الاسم العربي مفقود',
        'missing Arabic title',
      ),
      ProductImportIssueReason.missingCategory => _t(
        'القسم مفقود',
        'missing category',
      ),
      ProductImportIssueReason.invalidPrice => _t(
        'السعر غير صالح',
        'invalid price',
      ),
      ProductImportIssueReason.invalidStock => _t(
        'المخزون غير صالح',
        'invalid stock',
      ),
    };
    return isArabic ? 'العنصر $index: $why' : 'Item $index: $why';
  }

  String get closeLabel => _t('إغلاق', 'Close');
  String get scrapeSocial => _t('استيراد من السوشيال', 'Social Import');
  String get aiMarketAssistant => _t('مستشار السوق AI', 'AI Market Assistant');
  String get askMarketPlaceholder => _t(
    'اسأل عن الموضة الأكثر طلباً في منطقتك...',
    'Ask about trending styles in your area...',
  );
  String get markReadyCollection => _t('جاهز للتجميع بالهب', 'Ready for Hub');
  String get startProcessing => _t('بدء التجهيز', 'Start Processing');

  // Collector & Hubs
  String get navHubs => _t('المراكز', 'Micro-Hubs');
  String get navConsolidate => _t('التجميع', 'Consolidate');
  String get consolidateBatch =>
      _t('تجميع الطلبات في شحنة', 'Consolidate Batch');
  String get assignDriver => _t('تعيين كابتن التوصيل', 'Assign Driver');
  String get activeHubs => _t('مراكز التجميع النشطة', 'Active Micro-Hubs');
  String get hubPackages => _t('طرود المركز', 'Hub Packages');

  // Driver
  String get verifyDoorstepOtp =>
      _t('تأكيد التسليم بكود العميل', 'Confirm delivery with customer code');
  String get otpDialogHelp => _t(
    'اطلب من العميل كود التسليم الظاهر في تطبيقه (في صفحة طلباته) وأدخله هنا. بعد التأكيد يُسجَّل الطلب كمُسلَّم ويُحوَّل المبلغ.',
    "Ask the customer for the delivery code shown in their app (My Orders) and enter it here. Once confirmed, the order is marked delivered and the payout is settled.",
  );
  String get startDelivery => _t('بدء التوصيل', 'Out for Delivery');
  String get driverOnline => _t('متاح للتوصيل', 'Online & Available');
  String get driverOffline => _t('غير متاح حالياً', 'Offline');
  String get updateGpsLocation => _t('تحديث الموقع المباشر', 'Update Live GPS');
  String get earnedFees => _t('أرباح التوصيل', 'Earned Fees');
  String get successRate => _t('نسبة النجاح', 'Success Rate');

  // Live map & tracking
  String get liveTracking => _t('التتبع المباشر', 'Live tracking');
  String get goOnline => _t('ابدأ العمل', 'Go online');
  String get goOffline => _t('إنهاء العمل', 'Go offline');
  String get youAreOnline => _t('أنت متصل', "You're online");
  String get youAreOffline => _t('أنت غير متصل', "You're offline");
  String get recenter => _t('موقعي', 'My location');
  String get locationDisabledTitle =>
      _t('خدمة الموقع متوقفة', 'Location services are off');
  String get locationDisabledBody => _t(
    'فعّل الـ GPS لنعرض موقعك على الخريطة ونحدّثه للعملاء.',
    'Turn on GPS so we can show your position and keep it updated.',
  );
  String get locationDeniedTitle =>
      _t('نحتاج إذن الموقع', 'Location permission needed');
  String get locationDeniedBody => _t(
    'اسمح للتطبيق بالوصول لموقعك لتتبع التوصيل مباشرة.',
    'Allow location access to track deliveries live.',
  );
  String get openSettings => _t('فتح الإعدادات', 'Open settings');
  String get allowLocation => _t('السماح بالموقع', 'Allow location');
  String get noActiveDeliveries =>
      _t('لا توجد توصيلات نشطة', 'No active deliveries');
  String get approxLocation => _t(
    'الموقع تقريبي حسب العنوان',
    'Approximate location (from the address)',
  );
  String get sellerHintReady => _t(
    'تم تجهيزه ✓ بانتظار تجميعه في الهب',
    'Prepared ✓ waiting to be collected at the hub',
  );
  String get sellerHintInHub =>
      _t('داخل الهب، بانتظار تعيين سائق', 'In the hub, waiting for a driver');
  String get sellerHintTransit =>
      _t('في الطريق للعميل', 'On its way to the customer');
  String get sellerHintDelivered => _t('تم التسليم ✓', 'Delivered ✓');
  String get manualUpdateTitle =>
      _t('تحديث حالة طلب برقمه', 'Update an order by its number');
  String get manualUpdateHelp => _t(
    'لو طلب جديد لا يظهر في القائمة، أدخل رقمه (مثل ORD-340182) وغيّر حالته.',
    "If a new order isn't listed, enter its number (e.g. ORD-340182) and change its status.",
  );
  String get orderNumberField => _t('رقم الطلب', 'Order number');
  String get stepCollected => _t('تم الاستلام', 'Collected');
  String get stepOnTheWay => _t('في الطريق', 'On the way');
  String get stepArrived => _t('وصلت', 'Arrived');
  String get stepDelivered => _t('تم التسليم', 'Delivered');
  String get iHaveArrived => _t('وصلت للعميل', "I've arrived");
  String get arrivedHint => _t(
    'اطلب كود الـ OTP من العميل ثم أكّد التسليم',
    'Ask the customer for the OTP, then confirm delivery',
  );
  String get trackingLive => _t('التتبع المباشر شغال', 'Live tracking on');
  String get trackingPaused => _t('التتبع متوقف', 'Tracking paused');
  String get trackingPausedHint => _t(
    'شغّل الاتصال ليظهر موقعك للعميل',
    'Go online so your position is shared',
  );
  String updatedAgo(int seconds) => isArabic
      ? (seconds < 5 ? 'الآن' : 'منذ $seconds ث')
      : (seconds < 5 ? 'just now' : '${seconds}s ago');
  String get farFromDestination => _t(
    'أنت بعيد جداً عن الوجهة، لن يتم رسم المسار',
    'You are too far from the destination, route not shown',
  );
  String get destination => _t('الوجهة', 'Destination');
  String get routeUnavailable => _t(
    'تعذّر تحميل المسار، يتم عرض خط مباشر',
    'Route unavailable, showing a straight line',
  );
  String etaMinutes(int minutes) => isArabic ? '$minutes د' : '$minutes min';
  String distanceKm(double km) {
    final v = km >= 10 ? km.toStringAsFixed(0) : km.toStringAsFixed(1);
    return isArabic ? '$v كم' : '$v km';
  }

  String get locationSyncFailed =>
      _t('تعذّر تحديث موقعك على الخادم', 'Could not sync your location');
  String get nearestHub => _t('أقرب مركز', 'Nearest hub');
  String get backToHub =>
      _t('رجوع لقائمة المركز', 'Back to hub overview');
  String get viewHubPackages => _t('عرض طرود المركز', 'View hub packages');
  String get packagesInHub => _t('الطرود بالمركز', 'Packages in hub');
  String get inTransit => _t('في الطريق', 'In transit');
  String driverLabel(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return isArabic ? 'كابتن التوصيل' : 'Driver';
    if (isArabic) {
      if (trimmed.startsWith('الكابتن') || trimmed.startsWith('كابتن')) {
        return trimmed;
      }
      return 'الكابتن $trimmed';
    }
    if (trimmed.toLowerCase().startsWith('driver ')) return trimmed;
    return 'Driver $trimmed';
  }

  /// Wraps phone numbers with Unicode Left-to-Right Isolate so leading `+`
  /// stays on the left inside Arabic RTL strings.
  String ltrPhone(String phone) {
    final trimmed = phone.trim();
    if (trimmed.isEmpty) return '';
    return '\u2066$trimmed\u2069';
  }

  // Collector workflow & stage hints
  String get collectorGuide => _t(
    'مسار العمل: ١) جمّع طلبات التجار في طرد  ←  ٢) عيّن كابتن للطرد  ←  ٣) يضغط الكابتن «بدء التوصيل» فتظهر رحلته لايف على الخريطة.',
    'Workflow: 1) Consolidate merchant orders into a batch  →  2) Assign a driver  →  3) Driver taps "Out for Delivery" to start live tracking.',
  );
  String get consolidateThisOrder =>
      _t('تجميع في طرد بالمركز', 'Consolidate into batch');
  String get changeDriver => _t('تغيير الكابتن', 'Change driver');
  String get collectorNextConsolidate => _t(
    'الخطوة التالية: الطلب جاهز عند التاجر — اضغط لتجميعه في طرد بالمركز.',
    'Next step: Merchant packed this order — consolidate it into a hub batch.',
  );
  String get collectorNextAssign => _t(
    'الخطوة التالية: الطرد داخل المركز بدون سائق — عيّن كابتن التوصيل الآن.',
    'Next step: Batch is at the hub without a driver — assign a courier now.',
  );
  String get collectorNextDriverStart => _t(
    'دورك اكتمل لهذه الشحنة ✓ — بانتظار قيام الكابتن بفتح تطبيق المندوب والضغط على «بدء التوصيل» ليبدأ التتبع المباشر.',
    'Hub prep complete ✓ — Waiting for the driver to open the Courier app and tap "Out for Delivery" to begin live tracking.',
  );
  String get collectorNextInTransit => _t(
    'الكابتن في الطريق للعميل — يظهر موقعه المباشر الآن حتى تأكيد الـ OTP.',
    'Driver is on the way to the customer — live position updates until OTP delivery confirmation.',
  );
  String get collectorNextDelivered => _t(
    'تم تسليم الشحنة وتأكيد الـ OTP بنجاح ✓.',
    'Delivered & OTP verified ✓.',
  );
  String get filterNeedsConsolidation =>
      _t('تحتاج تجميع', 'Needs batch');
  String get filterNeedsDriver => _t('بدون كابتن', 'Needs driver');
  String get filterReadyForDriver =>
      _t('بانتظار الكابتن', 'Ready for pickup');
  String get handledLabel => _t('إجمالي الطلبات', 'Handled');
  String get pendingLabel => _t('قيد التجميع', 'Pending');
  String get inHubLabel => _t('بالمركز', 'In Hub');
  String get dispatchedLabel => _t('في الطريق', 'Dispatched');
  String activeDeliveriesCount(int n) =>
      isArabic ? '$n توصيلات نشطة' : '$n active deliveries';
  String get driverLocationPending => _t(
    'موقع الكابتن غير متاح بعد',
    "Driver's live location isn't available yet",
  );
  String get cancel => _t('إلغاء', 'Cancel');

  // Admin
  String get navOverview => _t('التحليلات', 'Overview');
  String get navUsers => _t('المستخدمون', 'Users');
  String get navManagement => _t('الإدارة', 'Manage');
  String get brandsAndContracts =>
      _t('البراندات والعقود', 'Brands & Contracts');
  String get aiModelMetrics => _t('مؤشرات ResNet-50', 'ResNet-50 Metrics');
  String get addUser => _t('إضافة مستخدم', 'Add User');
  String get addBrand => _t('إضافة عقد براند', 'Add Brand Contract');
  String get approve => _t('اعتماد', 'Approve');
  String get suspend => _t('إيقاف', 'Suspend');
  String get activate => _t('تفعيل', 'Activate');

  // Shipping & Uber-style Live Tracking
  String get myShippingTitle => _t('طلباتي وشحناتي', 'My Shipping');
  String get searchParcelHint =>
      _t('ابحث برقم الطلب أو المنتج...', 'Search your parcel...');
  String get filterAll => _t('الكل', 'All');
  String get filterTransit => _t('في الطريق', 'Transit');
  String get filterOnProcess => _t('قيد التجهيز', 'On Process');
  String get filterDelivered => _t('تم التسليم', 'Delivered');
  String get searchingParcel =>
      _t('جاري البحث عن شحنتك...', 'Searching your parcel...');
  String get trackPackageTitle => _t('تتبع الشحنة', 'Track Package');
  String get fromLabel => _t('من', 'From');
  String get toLabel => _t('إلى', 'To');
  String get orderCostLabel => _t('التكلفة', 'Order Cost');
  String get customerLabel => _t('العميل', 'Customer');
  String get bookingLabel => _t('رقم الشحنة', 'Booking');
  String get deliveryAgentLabel => _t('مندوب التوصيل', 'Delivery');
  String arrivingInMinutes(int mins) =>
      isArabic ? 'يصل خلال $mins د' : 'arriving in $mins min';
  String awayMinutes(int mins) =>
      isArabic ? 'على بُعد $mins د' : '$mins min Away';
  String kmLeftLabel(double km) {
    final v = km >= 10 ? km.toStringAsFixed(0) : km.toStringAsFixed(1);
    return isArabic ? 'متبقي $v كم' : '$v km left';
  }

  String get waitingDriverAssign =>
      _t('بانتظار تعيين المندوب', 'Assigning a courier');
  String get driverHeadingFromHub =>
      _t('الشحنة في مركز التجميع وجاهزة للتحرك', 'Ready at the micro-hub');
  String get deliveredSuccessBanner =>
      _t('تم تسليم الشحنة بنجاح ✓', 'Package delivered successfully ✓');
  String get phoneCopied =>
      _t('تم نسخ رقم الهاتف', 'Phone number copied');
  String get copyPhone => _t('نسخ رقم الهاتف', 'Copy phone number');
  String get simulateDrive => _t('محاكاة القيادة', 'Simulate drive');
  String get stopSimulation => _t('إيقاف المحاكاة', 'Stop simulation');
  String get simulatingDrive =>
      _t('محاكاة مباشرة على الخريطة', 'Live route simulation');
  String get pinCurrentLocation =>
      _t('تحديد موقعي الحالي بالـ GPS', 'Pin my current GPS location');
  String get locationPinned =>
      _t('تم تثبيت الموقع على الخريطة ✓', 'GPS coordinates pinned ✓');
  String get openTrackMap => _t('تتبع على الخريطة', 'Live Track');

  // Delivery Completed Celebration
  String get orderDeliveredTitle =>
      _t('تم تسليم الطلب بنجاح!', 'Order Delivered!');
  String get deliveryCompletedDriverTitle =>
      _t('تم تأكيد التسليم بنجاح!', 'Delivery Confirmed!');
  String get orderDeliveredCustomerSubtitle => _t(
    'وصلت شحنتك بالسلامة وتم تأكيد الاستلام بنجاح. نتمنى لك تجربة رائعة مع عرب أورا.',
    'Your parcel arrived safely and delivery is confirmed. Enjoy shopping with Arab Aura!',
  );
  String get orderDeliveredDriverSubtitle => _t(
    'تم التحقق من كود التسليم (OTP) وتسجيل الشحنة كمُسلّمة وتحويل المستحقات للمحفظة.',
    'Doorstep OTP verified! Order marked as delivered and payouts settled to wallets.',
  );
  String get otpVerifiedBadge => _t('تم توثيق الـ OTP ✓', 'OTP Verified ✓');
  String get backToOrders => _t('العودة للطلبات', 'Back to Orders');
  String get backToDeliveries => _t('العودة للتوصيلات', 'Back to Deliveries');
  String get viewTrackingDetails =>
      _t('عرض تفاصيل الشحنة', 'View Order Details');
  String get tapToCelebrateDelivery =>
      _t('اضغط لعرض شاشة التهنئة', 'Tap to celebrate');

  // Seller Orders Details
  String get pendingReviewFilter =>
      _t('بانتظار المراجعة', 'Pending Review');
  String get readyForHubFilter => _t('جاهز للهب', 'Ready for Hub');
  String get inHubFilter => _t('داخل المركز', 'In Hub');
  String get viewOrderDetails => _t('التفاصيل الكاملة', 'Full details');
  String get shippingFeeLabel => _t('رسوم الشحن', 'Shipping Fee');
  String get itemsSubtotalLabel => _t('قيمة المنتجات', 'Items Total');
  String get paymentStatusLabel => _t('حالة الدفع', 'Payment Status');
  String get assignedHubLabel => _t('مركز التجميع', 'Assigned Hub');
  String get totalOrdersLabel => _t('إجمالي الطلبات', 'Total Orders');
  String get needsConfirmationLabel =>
      _t('تحتاج تأكيد', 'Needs Confirmation');
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  bool isSupported(Locale locale) {
    return locale.languageCode == 'ar' || locale.languageCode == 'en';
  }

  @override
  Future<AppStrings> load(Locale locale) {
    return SynchronousFuture<AppStrings>(AppStrings(locale));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppStrings> old) => false;
}

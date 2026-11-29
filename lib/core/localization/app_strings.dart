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

  String get merchantTitleStart => _t('سجّل', 'Register');
  String get merchantTitleEnd => _t('كتاجر', 'as a merchant');
  String get merchantSubtitle => _t(
    'أدخل بيانات متجرك لنراجعها ونفعّل حسابك بسرعة',
    'Enter your store details and we will review and activate your account quickly',
  );
  String get storeName => _t('اسم المتجر / البراند', 'Store / brand name');
  String get ownerName => _t('اسم المالك بالكامل', 'Owner full name');
  String get commercialRegister =>
      _t('رقم السجل التجاري', 'Commercial register number');
  String get taxNumber =>
      _t('الرقم الضريبي (اختياري)', 'Tax number (optional)');
  String get storeAddress => _t('عنوان المتجر', 'Store address');
  String get commercialRegisterPhoto =>
      _t('صورة السجل التجاري', 'Commercial register photo');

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
  String get comingSoon => _t('هذه الصفحة قيد التطوير', 'This page is under development');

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
  String get browseAllProducts => _t('تصفّح كل المنتجات', 'Browse all products');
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

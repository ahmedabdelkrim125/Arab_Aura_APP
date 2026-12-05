import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/errors/failure.dart';
import 'package:arab_ora_app/core/errors/failure_message.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/network/api_endpoints.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';
import 'package:arab_ora_app/core/widgets/app_text_field.dart';
import '../../auth/data/models/user_model.dart';
import '../../auth/widgets/choice_group.dart';
import '../../home/shell/home_colors.dart';
import '../data/repo/admin_repo.dart';

class AdminUsersPage extends StatefulWidget {
  const AdminUsersPage({super.key});

  @override
  State<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends State<AdminUsersPage> {
  bool _loading = true;
  Failure? _failure;
  List<UserModel> _users = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failure = null;
    });
    final res = await getIt<AdminRepo>().getUsers();
    if (!mounted) return;
    res.fold(
      (f) => setState(() {
        _loading = false;
        _failure = f;
      }),
      (list) => setState(() {
        _loading = false;
        _users = list;
      }),
    );
  }

  Future<void> _toggleStatus(UserModel u) async {
    final next = u.status == 'suspended' ? 'active' : 'suspended';
    final res = await getIt<AdminRepo>().updateUser(u.id, status: next);
    if (!mounted) return;
    final strings = AppStrings.of(context);
    res.fold(
      (f) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(f),
        title: FailureMessage.title(strings, f),
        message: FailureMessage.message(strings, f),
      ),
      (_) => _load(),
    );
  }

  Future<void> _deleteUser(UserModel u) async {
    final res = await getIt<AdminRepo>().deleteUser(u.id);
    if (!mounted) return;
    final strings = AppStrings.of(context);
    res.fold(
      (f) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(f),
        title: FailureMessage.title(strings, f),
        message: FailureMessage.message(strings, f),
      ),
      (_) => _load(),
    );
  }

  Future<void> _addUser() async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    var role = ApiRoles.seller;
    final strings = AppStrings.of(context);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(strings.addUser),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 10.h,
              children: [
                AppTextField(controller: nameCtrl, hint: strings.fullName),
                AppTextField(controller: emailCtrl, hint: strings.email),
                AppTextField(controller: phoneCtrl, hint: strings.phone),
                ChoiceGroup<String>(
                  label: '',
                  values: const [
                    ApiRoles.customer,
                    ApiRoles.seller,
                    ApiRoles.collector,
                    ApiRoles.driver,
                  ],
                  selected: role,
                  labelOf: (v) => v,
                  onChanged: (v) => setLocal(() => role = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(strings.isArabic ? 'إلغاء' : 'Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(strings.addUser),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    final res = await getIt<AdminRepo>().createUser(
      name: nameCtrl.text,
      email: emailCtrl.text,
      phone: phoneCtrl.text,
      role: role,
    );
    if (!mounted) return;
    res.fold(
      (f) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(f),
        title: FailureMessage.title(strings, f),
        message: FailureMessage.message(strings, f),
      ),
      (_) => _load(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: palette.brand,
        backgroundColor: palette.card,
        onRefresh: _load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 16.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      strings.navUsers,
                      style: AppTextStyles.authTitle(
                        context,
                      ).copyWith(fontSize: 26.sp),
                    ),
                    SizedBox(
                      width: 140.w,
                      child: AppButton(
                        label: strings.addUser,
                        onPressed: _addUser,
                        height: 42.h,
                        radius: 12.r,
                        backgroundColor: palette.brand,
                        foregroundColor: palette.onBrand,
                        textStyle: AppTextStyles.caption(
                          context,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_loading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_failure != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 12.h,
                    children: [
                      Text(FailureMessage.message(strings, _failure!)),
                      AppButton(
                        label: strings.retry,
                        width: 150.w,
                        height: 44.h,
                        onPressed: _load,
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
                sliver: SliverList.separated(
                  itemCount: _users.length,
                  separatorBuilder: (_, _) => SizedBox(height: 10.h),
                  itemBuilder: (context, index) {
                    final u = _users[index];
                    final suspended = u.status == 'suspended';
                    return Container(
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: palette.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 2.h,
                              children: [
                                Text(
                                  u.name,
                                  style: AppTextStyles.fieldLabel(context),
                                ),
                                Text(
                                  '${u.email} • ${u.role.toUpperCase()}',
                                  style: AppTextStyles.caption(
                                    context,
                                  ).copyWith(fontSize: 12.sp),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => _toggleStatus(u),
                            child: Text(
                              suspended ? strings.activate : strings.suspend,
                              style: TextStyle(
                                color: suspended
                                    ? palette.accent
                                    : palette.error,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => _deleteUser(u),
                            icon: Icon(
                              SolarIconsOutline.trashBinTrash,
                              color: palette.error,
                              size: 20.r,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

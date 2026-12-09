import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/errors/failure_message.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';

import '../../../home/shell/home_colors.dart';
import '../../data/logic/product_importer.dart';
import '../../data/models/product_import.dart';
import '../../data/repo/seller_repo.dart';

enum _Phase { choose, preview, importing, done }

/// Bottom sheet that imports many products from a JSON file.
///
/// Flow: choose a file (or the bundled sample) -> preview what was found ->
/// import with live progress -> summary. Resolves to `true` when at least one
/// product was created so the caller can reload its list.
class ProductImportSheet extends StatefulWidget {
  const ProductImportSheet({super.key, required this.existingTitles});

  /// Titles already in the seller's store, used to skip duplicates.
  final Set<String> existingTitles;

  static Future<bool?> show(
    BuildContext context, {
    required Set<String> existingTitles,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (_) => ProductImportSheet(existingTitles: existingTitles),
    );
  }

  @override
  State<ProductImportSheet> createState() => _ProductImportSheetState();
}

class _ProductImportSheetState extends State<ProductImportSheet> {
  static const String _sampleAsset = 'assets/data/sample_products.json';

  _Phase _phase = _Phase.choose;
  bool _busy = false;
  String? _error;

  ProductImportParseResult? _parsed;
  late Set<String> _existing;
  ProductImportProgress? _progress;
  StreamSubscription<ProductImportProgress>? _sub;

  @override
  void initState() {
    super.initState();
    _existing = widget.existingTitles
        .map(ProductImportItem.normalizeTitle)
        .toSet();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final strings = AppStrings.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      const group = XTypeGroup(
        label: 'JSON',
        extensions: ['json'],
        mimeTypes: [
          'application/json',
          'text/plain',
          'application/octet-stream',
        ],
        uniformTypeIdentifiers: ['public.json', 'public.plain-text'],
      );
      final file = await openFile(acceptedTypeGroups: const [group]);
      if (file == null) {
        if (mounted) setState(() => _busy = false);
        return;
      }
      _handleText(await file.readAsString());
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = strings.fileReadError;
        });
      }
    }
  }

  Future<void> _useSample() async {
    final strings = AppStrings.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      _handleText(await rootBundle.loadString(_sampleAsset));
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = strings.fileReadError;
        });
      }
    }
  }

  void _handleText(String text) {
    if (!mounted) return;
    final strings = AppStrings.of(context);
    final result = ProductImportParser.parse(text);
    final fileError = result.fileError;
    if (fileError != null) {
      setState(() {
        _busy = false;
        _error = switch (fileError) {
          ProductImportFileError.invalidJson => strings.invalidJsonFile,
          ProductImportFileError.noProducts => strings.noProductsInFile,
          ProductImportFileError.tooMany => strings.tooManyProducts,
        };
      });
      return;
    }
    setState(() {
      _busy = false;
      _parsed = result;
      _phase = _Phase.preview;
    });
  }

  int get _duplicateCount {
    final items = _parsed?.items ?? const [];
    final seen = <String>{..._existing};
    var dupes = 0;
    for (final item in items) {
      if (!seen.add(item.dedupeKey)) dupes++;
    }
    return dupes;
  }

  void _startImport() {
    final items = _parsed?.items ?? const <ProductImportItem>[];
    setState(() {
      _phase = _Phase.importing;
      _progress = ProductImportProgress(total: items.length);
    });
    final importer = ProductImporter(repo: getIt<SellerRepo>());
    _sub = importer
        .run(items, existingTitles: _existing)
        .listen(
          (p) {
            if (!mounted) return;
            setState(() {
              _progress = p;
              if (p.finished) _phase = _Phase.done;
            });
          },
          onDone: () {
            if (mounted && _phase == _Phase.importing) {
              setState(() => _phase = _Phase.done);
            }
          },
        );
  }

  void _close() => Navigator.of(context).pop((_progress?.created ?? 0) > 0);

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return PopScope(
      canPop: _phase != _Phase.importing,
      child: Container(
        decoration: BoxDecoration(
          color: palette.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
        ),
        padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 24.h),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 14.h,
            children: [
              Center(
                child: Container(
                  width: 44.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              Text(
                strings.importSheetTitle,
                style: AppTextStyles.cardTitle(context),
              ),
              ...switch (_phase) {
                _Phase.choose => _chooseBody(palette, strings),
                _Phase.preview => _previewBody(palette, strings),
                _Phase.importing => _importingBody(palette, strings),
                _Phase.done => _doneBody(palette, strings),
              },
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _chooseBody(AppPalette palette, AppStrings strings) {
    return [
      Text(
        strings.importSheetHelp,
        style: AppTextStyles.cardDescription(context),
      ),
      Container(
        padding: EdgeInsets.all(12.r),
        decoration: BoxDecoration(
          color: palette.fieldFill,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: palette.border),
        ),
        child: Text(
          strings.importFormatHint,
          textDirection: TextDirection.ltr,
          style: AppTextStyles.caption(context),
        ),
      ),
      if (_error != null)
        Text(
          _error!,
          style: AppTextStyles.caption(context).copyWith(color: palette.error),
        ),
      AppButton(
        label: strings.pickJsonFile,
        isLoading: _busy,
        leading: const Icon(Icons.upload_file_rounded, size: 20),
        onPressed: _busy ? null : _pickFile,
        height: 52.h,
        backgroundColor: palette.brand,
        foregroundColor: palette.onBrand,
      ),
      AppButton(
        label: strings.useSampleData,
        variant: AppButtonVariant.outlined,
        leading: const Icon(Icons.auto_awesome_rounded, size: 20),
        onPressed: _busy ? null : _useSample,
        height: 48.h,
      ),
      TextButton(onPressed: _close, child: Text(strings.closeLabel)),
    ];
  }

  List<Widget> _previewBody(AppPalette palette, AppStrings strings) {
    final parsed = _parsed!;
    final dupes = _duplicateCount;
    final toImport = parsed.items.length - dupes;

    return [
      Text(
        strings.productsFound(parsed.total),
        style: AppTextStyles.fieldLabel(context),
      ),
      _StatRow(
        icon: Icons.check_circle_rounded,
        color: palette.accent,
        text: strings.importValidCount(toImport),
      ),
      if (dupes > 0)
        _StatRow(
          icon: Icons.content_copy_rounded,
          color: palette.textSecondary,
          text: strings.importDuplicateCount(dupes),
        ),
      if (parsed.issues.isNotEmpty) ...[
        _StatRow(
          icon: Icons.error_rounded,
          color: palette.error,
          text: strings.importInvalidCount(parsed.issues.length),
        ),
        for (final issue in parsed.issues.take(4))
          Padding(
            padding: EdgeInsetsDirectional.only(start: 28.w),
            child: Text(
              strings.importIssueRow(issue.index, issue.reason),
              style: AppTextStyles.caption(context),
            ),
          ),
      ],
      AppButton(
        label: strings.startImport(toImport),
        onPressed: toImport == 0 ? null : _startImport,
        height: 52.h,
        backgroundColor: palette.brand,
        foregroundColor: palette.onBrand,
      ),
      TextButton(
        onPressed: () => setState(() {
          _phase = _Phase.choose;
          _parsed = null;
        }),
        child: Text(strings.pickJsonFile),
      ),
    ];
  }

  List<Widget> _importingBody(AppPalette palette, AppStrings strings) {
    final p = _progress!;
    return [
      Text(strings.importing, style: AppTextStyles.fieldLabel(context)),
      ClipRRect(
        borderRadius: BorderRadius.circular(8.r),
        child: LinearProgressIndicator(
          value: p.fraction,
          minHeight: 10.h,
          color: palette.accent,
          backgroundColor: palette.border,
        ),
      ),
      Text(
        strings.importProgressLabel(p.done, p.total),
        style: AppTextStyles.caption(context),
      ),
    ];
  }

  List<Widget> _doneBody(AppPalette palette, AppStrings strings) {
    final p = _progress!;
    return [
      Text(
        p.aborted ? strings.importAborted : strings.importDone,
        style: AppTextStyles.fieldLabel(context)
            .copyWith(color: p.aborted ? palette.error : palette.accent),
      ),
      _StatRow(
        icon: Icons.check_circle_rounded,
        color: palette.accent,
        text: strings.importCreated(p.created),
      ),
      if (p.skipped > 0)
        _StatRow(
          icon: Icons.content_copy_rounded,
          color: palette.textSecondary,
          text: strings.importSkipped(p.skipped),
        ),
      if (p.failed > 0) ...[
        _StatRow(
          icon: Icons.error_rounded,
          color: palette.error,
          text: strings.importFailed(p.failed),
        ),
        for (final f in p.failures.take(4))
          Padding(
            padding: EdgeInsetsDirectional.only(start: 28.w),
            child: Text(
              '${f.item.titleAr}: ${FailureMessage.message(strings, f.failure)}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption(context),
            ),
          ),
      ],
      AppButton(
        label: strings.closeLabel,
        onPressed: _close,
        height: 52.h,
        backgroundColor: palette.brand,
        foregroundColor: palette.onBrand,
      ),
    ];
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8.w,
      children: [
        Icon(icon, size: 20.r, color: color),
        Expanded(
          child: Text(text, style: AppTextStyles.cardDescription(context)),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/errors/failure_message.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';
import 'package:arab_ora_app/core/widgets/app_text_field.dart';

import '../../orders/data/models/order_model.dart';
import '../../orders/data/repo/orders_repo.dart';
import '../../orders/pages/order_delivered_success_page.dart';

/// Order actions a driver can take, shared by the deliveries list and the
/// live map so both behave identically.
class DeliveryActions {
  DeliveryActions._();

  /// `PUT /orders/{id}/status` -> `out_for_delivery`. Returns true on success.
  static Future<bool> startDelivery(
    BuildContext context,
    OrderModel order,
  ) async {
    final strings = AppStrings.of(context);
    final res = await getIt<OrdersRepo>().updateOrderStatus(
      order.lookupId,
      status: 'out_for_delivery',
    );
    if (!context.mounted) return false;
    return res.fold(
      (f) {
        AppSnackBar.show(
          context,
          type: FailureMessage.snackType(f),
          title: FailureMessage.title(strings, f),
          message: FailureMessage.message(strings, f),
        );
        return false;
      },
      (_) {
        AppSnackBar.success(
          context,
          order.orderNumber,
          OrderModel.localizedStatus('out_for_delivery', strings.isArabic),
        );
        return true;
      },
    );
  }

  /// Asks for the customer's doorstep OTP and calls
  /// `POST /orders/{id}/verify-otp`. Returns true when delivery was confirmed.
  static Future<bool> verifyOtp(BuildContext context, OrderModel order) async {
    final strings = AppStrings.of(context);
    final code = await showDialog<String>(
      context: context,
      builder: (_) => _OtpDialog(orderNumber: order.orderNumber),
    );
    if (code == null || code.isEmpty || !context.mounted) return false;

    final res = await getIt<OrdersRepo>().verifyOrderOtp(order.lookupId, code);
    if (!context.mounted) return false;
    return res.fold(
      (f) {
        AppSnackBar.show(
          context,
          type: FailureMessage.snackType(f),
          title: FailureMessage.title(strings, f),
          message: FailureMessage.message(strings, f),
        );
        return false;
      },
      (msg) async {
        AppSnackBar.success(context, order.orderNumber, msg);
        await OrderDeliveredSuccessPage.show(
          context,
          order: order,
          isDriverView: true,
        );
        return true;
      },
    );
  }
}

/// Owns its [TextEditingController] so it is disposed only after the dialog's
/// closing animation has finished (disposing it right after `showDialog`
/// returns crashes the still-animating text field).
class _OtpDialog extends StatefulWidget {
  const _OtpDialog({required this.orderNumber});

  final String orderNumber;

  @override
  State<_OtpDialog> createState() => _OtpDialogState();
}

class _OtpDialogState extends State<_OtpDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return AlertDialog(
      title: Text('${strings.verifyDoorstepOtp} • ${widget.orderNumber}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(strings.otpDialogHelp),
          AppTextField(
            controller: _controller,
            hint: strings.doorstepOtpLabel,
            keyboardType: TextInputType.number,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(strings.verifyCodeButton),
        ),
      ],
    );
  }
}

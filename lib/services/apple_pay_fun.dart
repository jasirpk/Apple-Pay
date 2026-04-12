import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:tap_apple_pay_flutter/models/app_pay_config.dart';
import 'package:tap_apple_pay_flutter/models/enums/enums.dart';
import 'package:tap_apple_pay_flutter/tap_apple_pay_flutter.dart';

class ApplePayFun {
  Future<void> setApplePay() async {
    TapApplePayFlutter.setupApplePayConfiguration(
      sandboxKey: "sandboxKey",
      productionKey: "productionKey",
      sdkMode: SdkMode.sandbox,
      merchantId: "merchantId",
    );

    try {
      var result = await TapApplePayFlutter.setupApplePay;

      debugPrint("Setup apple pay result >>> $result");
    } catch (ex) {
      debugPrint("Error >>>>>>> $ex");
    }
  }

  Future<Map<String, dynamic>> getTapToken(String tripTotal, dynamic tripCurrency, {int retryCount = 0}) async {
    try {
      var result = await TapApplePayFlutter.getTapToken(
        config: ApplePayConfig(
          transactionCurrency: getCurrencyCode(tripCurrency),
          allowedCardNetworks: [AllowedCardNetworks.VISA, AllowedCardNetworks.MASTERCARD],
          applePayMerchantId: "applePayMerchantId",
          amount: double.tryParse(tripTotal.toString()) ?? 0,
          merchantCapabilities: [MerchantCapabilities.ThreeDS, MerchantCapabilities.Debit, MerchantCapabilities.Credit],
        ),
      );
      log(result.toString());

      if (result['success'] == true) {
        return {
          'success': true,
          'token': result['data']['token'],
          'card_last_four': result['data']['card_last_four'],
          'card_first_six': result['data']['card_first_six'],
          'card_exp_month': result['data']['card_exp_month'],
          'card_exp_year': result['data']['card_exp_year'],
        };
      }
      // 👇 User cancelled or failed — return immediately, NO retry
      debugPrint("Apple Pay cancelled or failed by user");
      return {'success': false, 'token': ''};
    } catch (ex) {
      // 👇 Only retry on actual exceptions (network issues etc.)
      if (retryCount < 2) {
        debugPrint("Exception, retrying... attempt ${retryCount + 1}");
        return await getTapToken(tripTotal, tripCurrency, retryCount: retryCount + 1);
      }

      debugPrint("Error >>>>>>> $ex");
      return {'success': false, 'token': ''};
    }
  }

  TapCurrencyCode getCurrencyCode(String currency) {
    switch (currency.toUpperCase()) {
      case "KWD":
        return TapCurrencyCode.KWD; // Kuwait
      case "SAR":
        return TapCurrencyCode.SAR; // Saudi Arabia
      case "QAR":
        return TapCurrencyCode.QAR; // Qatar
      case "AED":
        return TapCurrencyCode.AED; // UAE
      case "BHD":
        return TapCurrencyCode.BHD; // Bahrain
      case "OMR":
        return TapCurrencyCode.OMR; // Oman
      case "EGP":
        return TapCurrencyCode.EGP; // Egypt
      case "USD":
        return TapCurrencyCode.USD; // USA
      default:
        return TapCurrencyCode.KWD;
    }
  }
}

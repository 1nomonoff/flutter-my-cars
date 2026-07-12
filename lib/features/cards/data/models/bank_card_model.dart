import 'package:freezed_annotation/freezed_annotation.dart';

part 'bank_card_model.freezed.dart';
part 'bank_card_model.g.dart';

@freezed
abstract class BankCardModel with _$BankCardModel {
  const factory BankCardModel({
    required String id,
    required String last4,
    @Default('') String cardNumber,
    required String brand,
    required String holderName,
    required String expiry,
    @Default(false) bool isVirtual,
    required String createdAt,
  }) = _BankCardModel;

  factory BankCardModel.fromJson(Map<String, dynamic> json) =>
      _$BankCardModelFromJson(json);
}

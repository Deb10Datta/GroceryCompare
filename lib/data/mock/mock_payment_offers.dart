import '../models/payment_method.dart';
import '../models/payment_offer.dart';

const List<PaymentOffer> mockPaymentOffers = [
  PaymentOffer(
    platformId: 'blinkit',
    method: PaymentMethod.upi,
    discountPercent: 10,
    maxDiscountCap: 40,
    minBasketValue: 149,
  ),
  PaymentOffer(
    platformId: 'zepto',
    method: PaymentMethod.creditCard,
    discountPercent: 15,
    maxDiscountCap: 75,
    minBasketValue: 199,
  ),
  PaymentOffer(
    platformId: 'instamart',
    method: PaymentMethod.wallet,
    discountPercent: 12,
    maxDiscountCap: 50,
    minBasketValue: 199,
  ),
  PaymentOffer(
    platformId: 'bigbasket',
    method: PaymentMethod.debitCard,
    discountPercent: 8,
    maxDiscountCap: 60,
    minBasketValue: 299,
  ),
  PaymentOffer(
    platformId: 'jiomart',
    method: PaymentMethod.upi,
    discountPercent: 10,
    maxDiscountCap: 50,
    minBasketValue: 199,
  ),
  PaymentOffer(
    platformId: 'blinkit',
    method: PaymentMethod.creditCard,
    discountPercent: 12,
    maxDiscountCap: 60,
    minBasketValue: 299,
  ),
  PaymentOffer(
    platformId: 'zepto',
    method: PaymentMethod.netBanking,
    discountPercent: 5,
    maxDiscountCap: 60,
    minBasketValue: 249,
  ),
  PaymentOffer(
    platformId: 'amazonfresh',
    method: PaymentMethod.creditCard,
    discountPercent: 10,
    maxDiscountCap: 65,
    minBasketValue: 249,
  ),
  PaymentOffer(
    platformId: 'amazonfresh',
    method: PaymentMethod.upi,
    discountPercent: 6,
    maxDiscountCap: 40,
    minBasketValue: 199,
  ),
  PaymentOffer(
    platformId: 'flipkartminutes',
    method: PaymentMethod.upi,
    discountPercent: 12,
    maxDiscountCap: 55,
    minBasketValue: 199,
  ),
  PaymentOffer(
    platformId: 'flipkartminutes',
    method: PaymentMethod.debitCard,
    discountPercent: 7,
    maxDiscountCap: 45,
    minBasketValue: 299,
  ),
];

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cave_x/core/config/app_config.dart';
import 'package:cave_x/core/di/injection.dart';
import 'package:cave_x/features/cart/data/models/cart_model.dart';
import 'package:cave_x/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:cave_x/features/cart/presentation/cubit/cart_state.dart';
import 'package:cave_x/features/cart/presentation/screens/cart_screen.dart';

void main() {
  testWidgets('CartScreen renders cart items without crashing', (tester) async {
    AppConfig.initialize(flavor: AppFlavor.dev);
    await initDependencies();

    final testJson = {
      "cart_id": 4,
      "cart_uuid": "b4d00aa3-3f40-4ec7-9f0e-8ffe0e071c15",
      "currency": "EGP",
      "tax_rate_percent": 14,
      "subtotal_piastres": 4999900,
      "discount_piastres": 0,
      "tax_piastres": 699986,
      "shipping_fee_piastres": 0,
      "total_piastres": 5699886,
      "items_count": 1,
      "free_shipping_threshold_piastres": 100000,
      "items": [
        {
          "id": 2,
          "product_id": 1,
          "variant_id": null,
          "name_en": "ASUS ROG Strix GeForce RTX 4080 SUPER 16GB OC",
          "name_ar": "كارت شاشة أسوس روج ستريكس آر تي إكس 4080 سوبر 16 جيجا",
          "brand_name": "ASUS ROG",
          "slug": "asus-rog-strix-geforce-rtx-4080-super-16gb",
          "sku": "GPU-ASUS-4080S-16G",
          "primary_image_url": "https://images.unsplash.com/photo-1587202372775-e229f172b9d7?auto=format&fit=crop&w=800&q=80",
          "unit_price_piastres": 4999900,
          "original_price_piastres": 5600000,
          "quantity": 1,
          "total_price_piastres": 4999900,
          "available_stock": 14,
          "is_in_stock": true
        }
      ]
    };

    final cart = CartModel.fromJson(testJson);
    final cartCubit = sl<CartCubit>();
    cartCubit.emit(CartLoaded(cart: cart));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cartCubit,
          child: const CartScreen(),
        ),
      ),
    );

    await tester.pump();
    expect(find.text('Shopping Cart'), findsOneWidget);
    expect(find.text('ASUS ROG Strix GeForce RTX 4080 SUPER 16GB OC'), findsOneWidget);
  });
}

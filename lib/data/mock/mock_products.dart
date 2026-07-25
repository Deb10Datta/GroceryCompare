import '../models/product.dart';

/// Mock catalog spanning all 12 grocery categories. Several products are
/// offered in more than one pack size (sharing a `familyId`) so the product
/// list can show pack-size pills the way a real quick-commerce catalog does
/// — e.g. "Amul Gold Full Cream Milk" as both 500 ml and 1 l rows under the
/// same family. Prices are realistic ballpark MRPs in ₹; per-platform
/// variation is layered on top in mock_price_offers.dart.
const List<Product> mockProducts = [
  // Fresh Vegetables
  Product(id: 'local_tomato_500g', familyId: 'local_tomato', categoryId: 'fresh_vegetables', brand: 'Local', name: 'Tomato', unit: '500 g', emoji: '🍅', basePrice: 25),
  Product(id: 'local_tomato_1kg', familyId: 'local_tomato', categoryId: 'fresh_vegetables', brand: 'Local', name: 'Tomato', unit: '1 kg', emoji: '🍅', basePrice: 45),
  Product(id: 'local_onion_500g', familyId: 'local_onion', categoryId: 'fresh_vegetables', brand: 'Local', name: 'Onion', unit: '500 g', emoji: '🧅', basePrice: 22),
  Product(id: 'local_onion_1kg', familyId: 'local_onion', categoryId: 'fresh_vegetables', brand: 'Local', name: 'Onion', unit: '1 kg', emoji: '🧅', basePrice: 40),
  Product(id: 'local_potato_500g', familyId: 'local_potato', categoryId: 'fresh_vegetables', brand: 'Local', name: 'Potato', unit: '500 g', emoji: '🥔', basePrice: 20),
  Product(id: 'local_potato_1kg', familyId: 'local_potato', categoryId: 'fresh_vegetables', brand: 'Local', name: 'Potato', unit: '1 kg', emoji: '🥔', basePrice: 35),
  Product(id: 'local_spinach_250g', familyId: 'local_spinach', categoryId: 'fresh_vegetables', brand: 'Local', name: 'Spinach (Palak)', unit: '250 g', emoji: '🥬', basePrice: 18),
  Product(id: 'local_capsicum_250g', familyId: 'local_capsicum', categoryId: 'fresh_vegetables', brand: 'Local', name: 'Capsicum', unit: '250 g', emoji: '🫑', basePrice: 30),
  Product(id: 'local_capsicum_500g', familyId: 'local_capsicum', categoryId: 'fresh_vegetables', brand: 'Local', name: 'Capsicum', unit: '500 g', emoji: '🫑', basePrice: 55),
  Product(id: 'local_carrot_500g', familyId: 'local_carrot', categoryId: 'fresh_vegetables', brand: 'Local', name: 'Carrot', unit: '500 g', emoji: '🥕', basePrice: 28),

  // Fresh Fruits
  Product(id: 'local_banana_6pc', familyId: 'local_banana', categoryId: 'fresh_fruits', brand: 'Local', name: 'Banana', unit: '6 pcs', emoji: '🍌', basePrice: 40),
  Product(id: 'local_banana_12pc', familyId: 'local_banana', categoryId: 'fresh_fruits', brand: 'Local', name: 'Banana', unit: '12 pcs', emoji: '🍌', basePrice: 75),
  Product(id: 'shimla_apple_4pc', familyId: 'shimla_apple', categoryId: 'fresh_fruits', brand: 'Shimla', name: 'Apple', unit: '4 pcs', emoji: '🍎', basePrice: 90),
  Product(id: 'shimla_apple_1kg', familyId: 'shimla_apple', categoryId: 'fresh_fruits', brand: 'Shimla', name: 'Apple', unit: '1 kg', emoji: '🍎', basePrice: 160),
  Product(id: 'local_mango_1kg', familyId: 'local_mango', categoryId: 'fresh_fruits', brand: 'Local', name: 'Mango', unit: '1 kg', emoji: '🥭', basePrice: 120),
  Product(id: 'local_watermelon_1pc', familyId: 'local_watermelon', categoryId: 'fresh_fruits', brand: 'Local', name: 'Watermelon', unit: '1 pc', emoji: '🍉', basePrice: 85),
  Product(id: 'nagpur_orange_1kg', familyId: 'nagpur_orange', categoryId: 'fresh_fruits', brand: 'Nagpur', name: 'Orange', unit: '1 kg', emoji: '🍊', basePrice: 95),
  Product(id: 'local_grapes_500g', familyId: 'local_grapes', categoryId: 'fresh_fruits', brand: 'Local', name: 'Grapes', unit: '500 g', emoji: '🍇', basePrice: 60),

  // Dairy, Bread & Eggs
  Product(id: 'amul_gold_milk_500ml', familyId: 'amul_gold_milk', categoryId: 'dairy_bread_eggs', brand: 'Amul', name: 'Gold Full Cream Milk', unit: '500 ml', emoji: '🥛', basePrice: 34),
  Product(id: 'amul_gold_milk_1l', familyId: 'amul_gold_milk', categoryId: 'dairy_bread_eggs', brand: 'Amul', name: 'Gold Full Cream Milk', unit: '1 l', emoji: '🥛', basePrice: 66),
  Product(id: 'mother_dairy_milk_500ml', familyId: 'mother_dairy_milk', categoryId: 'dairy_bread_eggs', brand: 'Mother Dairy', name: 'Toned Milk', unit: '500 ml', emoji: '🥛', basePrice: 28),
  Product(id: 'mother_dairy_milk_1l', familyId: 'mother_dairy_milk', categoryId: 'dairy_bread_eggs', brand: 'Mother Dairy', name: 'Toned Milk', unit: '1 l', emoji: '🥛', basePrice: 54),
  Product(id: 'amul_butter_100g', familyId: 'amul_butter', categoryId: 'dairy_bread_eggs', brand: 'Amul', name: 'Butter', unit: '100 g', emoji: '🧈', basePrice: 58),
  Product(id: 'amul_butter_500g', familyId: 'amul_butter', categoryId: 'dairy_bread_eggs', brand: 'Amul', name: 'Butter', unit: '500 g', emoji: '🧈', basePrice: 275),
  Product(id: 'britannia_bread_400g', familyId: 'britannia_bread', categoryId: 'dairy_bread_eggs', brand: 'Britannia', name: 'Bread', unit: '400 g', emoji: '🍞', basePrice: 45),
  Product(id: 'amul_cheese_slices_200g', familyId: 'amul_cheese_slices', categoryId: 'dairy_bread_eggs', brand: 'Amul', name: 'Cheese Slices', unit: '200 g', emoji: '🧀', basePrice: 125),
  Product(id: 'farm_eggs_6pc', familyId: 'farm_eggs', categoryId: 'dairy_bread_eggs', brand: 'Farm Fresh', name: 'Eggs', unit: '6 pcs', emoji: '🥚', basePrice: 48),
  Product(id: 'farm_eggs_12pc', familyId: 'farm_eggs', categoryId: 'dairy_bread_eggs', brand: 'Farm Fresh', name: 'Eggs', unit: '12 pcs', emoji: '🥚', basePrice: 90),
  Product(id: 'milky_mist_paneer_200g', familyId: 'milky_mist_paneer', categoryId: 'dairy_bread_eggs', brand: 'Milky Mist', name: 'Paneer', unit: '200 g', emoji: '🧀', basePrice: 85),
  Product(id: 'milky_mist_paneer_400g', familyId: 'milky_mist_paneer', categoryId: 'dairy_bread_eggs', brand: 'Milky Mist', name: 'Paneer', unit: '400 g', emoji: '🧀', basePrice: 165),

  // Rice, Atta & Dal
  Product(id: 'aashirvaad_atta_5kg', familyId: 'aashirvaad_atta', categoryId: 'rice_atta_dal', brand: 'Aashirvaad', name: 'Whole Wheat Atta', unit: '5 kg', emoji: '🌾', basePrice: 245),
  Product(id: 'aashirvaad_atta_10kg', familyId: 'aashirvaad_atta', categoryId: 'rice_atta_dal', brand: 'Aashirvaad', name: 'Whole Wheat Atta', unit: '10 kg', emoji: '🌾', basePrice: 480),
  Product(id: 'india_gate_basmati_1kg', familyId: 'india_gate_basmati', categoryId: 'rice_atta_dal', brand: 'India Gate', name: 'Basmati Rice', unit: '1 kg', emoji: '🍚', basePrice: 145),
  Product(id: 'india_gate_basmati_5kg', familyId: 'india_gate_basmati', categoryId: 'rice_atta_dal', brand: 'India Gate', name: 'Basmati Rice', unit: '5 kg', emoji: '🍚', basePrice: 680),
  Product(id: 'tata_sampann_toor_dal_500g', familyId: 'tata_sampann_toor_dal', categoryId: 'rice_atta_dal', brand: 'Tata Sampann', name: 'Toor Dal', unit: '500 g', emoji: '🫘', basePrice: 130),
  Product(id: 'tata_sampann_toor_dal_1kg', familyId: 'tata_sampann_toor_dal', categoryId: 'rice_atta_dal', brand: 'Tata Sampann', name: 'Toor Dal', unit: '1 kg', emoji: '🫘', basePrice: 255),
  Product(id: 'tata_sampann_chana_dal_500g', familyId: 'tata_sampann_chana_dal', categoryId: 'rice_atta_dal', brand: 'Tata Sampann', name: 'Chana Dal', unit: '500 g', emoji: '🫘', basePrice: 95),
  Product(id: 'tata_sampann_chana_dal_1kg', familyId: 'tata_sampann_chana_dal', categoryId: 'rice_atta_dal', brand: 'Tata Sampann', name: 'Chana Dal', unit: '1 kg', emoji: '🫘', basePrice: 185),
  Product(id: 'fortune_sona_masoori_5kg', familyId: 'fortune_sona_masoori', categoryId: 'rice_atta_dal', brand: 'Fortune', name: 'Sona Masoori Rice', unit: '5 kg', emoji: '🍚', basePrice: 340),
  Product(id: 'tata_sampann_moong_dal_500g', familyId: 'tata_sampann_moong_dal', categoryId: 'rice_atta_dal', brand: 'Tata Sampann', name: 'Moong Dal', unit: '500 g', emoji: '🫘', basePrice: 110),
  Product(id: 'tata_sampann_moong_dal_1kg', familyId: 'tata_sampann_moong_dal', categoryId: 'rice_atta_dal', brand: 'Tata Sampann', name: 'Moong Dal', unit: '1 kg', emoji: '🫘', basePrice: 215),

  // Oils, Ghee & Masala
  Product(id: 'fortune_sunflower_oil_1l', familyId: 'fortune_sunflower_oil', categoryId: 'oils_ghee_masala', brand: 'Fortune', name: 'Sunflower Oil', unit: '1 l', emoji: '🛢️', basePrice: 139),
  Product(id: 'fortune_sunflower_oil_5l', familyId: 'fortune_sunflower_oil', categoryId: 'oils_ghee_masala', brand: 'Fortune', name: 'Sunflower Oil', unit: '5 l', emoji: '🛢️', basePrice: 650),
  Product(id: 'saffola_gold_oil_1l', familyId: 'saffola_gold_oil', categoryId: 'oils_ghee_masala', brand: 'Saffola', name: 'Gold Oil', unit: '1 l', emoji: '🛢️', basePrice: 165),
  Product(id: 'amul_ghee_500ml', familyId: 'amul_ghee', categoryId: 'oils_ghee_masala', brand: 'Amul', name: 'Pure Ghee', unit: '500 ml', emoji: '🧈', basePrice: 320),
  Product(id: 'amul_ghee_1l', familyId: 'amul_ghee', categoryId: 'oils_ghee_masala', brand: 'Amul', name: 'Pure Ghee', unit: '1 l', emoji: '🧈', basePrice: 610),
  Product(id: 'tata_salt_1kg', familyId: 'tata_salt', categoryId: 'oils_ghee_masala', brand: 'Tata', name: 'Iodised Salt', unit: '1 kg', emoji: '🧂', basePrice: 28),
  Product(id: 'everest_turmeric_200g', familyId: 'everest_turmeric', categoryId: 'oils_ghee_masala', brand: 'Everest', name: 'Turmeric Powder', unit: '200 g', emoji: '🌿', basePrice: 55),
  Product(id: 'mdh_garam_masala_100g', familyId: 'mdh_garam_masala', categoryId: 'oils_ghee_masala', brand: 'MDH', name: 'Garam Masala', unit: '100 g', emoji: '🍛', basePrice: 95),
  Product(id: 'mdh_red_chilli_100g', familyId: 'mdh_red_chilli', categoryId: 'oils_ghee_masala', brand: 'MDH', name: 'Red Chilli Powder', unit: '100 g', emoji: '🌶️', basePrice: 65),

  // Snacks & Munchies
  Product(id: 'lays_classic_52g', familyId: 'lays_classic', categoryId: 'snacks_munchies', brand: "Lay's", name: 'Classic Salted', unit: '52 g', emoji: '🍟', basePrice: 20),
  Product(id: 'lays_classic_90g', familyId: 'lays_classic', categoryId: 'snacks_munchies', brand: "Lay's", name: 'Classic Salted', unit: '90 g', emoji: '🍟', basePrice: 40),
  Product(id: 'kurkure_masala_munch_55g', familyId: 'kurkure_masala_munch', categoryId: 'snacks_munchies', brand: 'Kurkure', name: 'Masala Munch', unit: '55 g', emoji: '🌽', basePrice: 20),
  Product(id: 'kurkure_masala_munch_90g', familyId: 'kurkure_masala_munch', categoryId: 'snacks_munchies', brand: 'Kurkure', name: 'Masala Munch', unit: '90 g', emoji: '🌽', basePrice: 35),
  Product(id: 'haldiram_aloo_bhujia_200g', familyId: 'haldiram_aloo_bhujia', categoryId: 'snacks_munchies', brand: "Haldiram's", name: 'Aloo Bhujia', unit: '200 g', emoji: '🥔', basePrice: 65),
  Product(id: 'haldiram_aloo_bhujia_400g', familyId: 'haldiram_aloo_bhujia', categoryId: 'snacks_munchies', brand: "Haldiram's", name: 'Aloo Bhujia', unit: '400 g', emoji: '🥔', basePrice: 120),
  Product(id: 'bingo_mad_angles_72g', familyId: 'bingo_mad_angles', categoryId: 'snacks_munchies', brand: 'Bingo', name: 'Mad Angles', unit: '72 g', emoji: '🥨', basePrice: 25),
  Product(id: 'haldiram_moong_dal_200g', familyId: 'haldiram_moong_dal_namkeen', categoryId: 'snacks_munchies', brand: "Haldiram's", name: 'Moong Dal Namkeen', unit: '200 g', emoji: '🥜', basePrice: 60),
  Product(id: 'haldiram_moong_dal_400g', familyId: 'haldiram_moong_dal_namkeen', categoryId: 'snacks_munchies', brand: "Haldiram's", name: 'Moong Dal Namkeen', unit: '400 g', emoji: '🥜', basePrice: 115),

  // Sweets, Chocolates & Ice Cream
  Product(id: 'cadbury_dairy_milk_55g', familyId: 'cadbury_dairy_milk', categoryId: 'sweets_chocolates_icecream', brand: 'Cadbury', name: 'Dairy Milk', unit: '55 g', emoji: '🍫', basePrice: 60),
  Product(id: 'cadbury_dairy_milk_110g', familyId: 'cadbury_dairy_milk', categoryId: 'sweets_chocolates_icecream', brand: 'Cadbury', name: 'Dairy Milk', unit: '110 g', emoji: '🍫', basePrice: 110),
  Product(id: 'amul_choc_icecream_500ml', familyId: 'amul_choc_icecream', categoryId: 'sweets_chocolates_icecream', brand: 'Amul', name: 'Chocolate Ice Cream', unit: '500 ml', emoji: '🍨', basePrice: 130),
  Product(id: 'amul_choc_icecream_1l', familyId: 'amul_choc_icecream', categoryId: 'sweets_chocolates_icecream', brand: 'Amul', name: 'Chocolate Ice Cream', unit: '1 l', emoji: '🍨', basePrice: 230),
  Product(id: 'kwality_cornetto_4pc', familyId: 'kwality_cornetto', categoryId: 'sweets_chocolates_icecream', brand: 'Kwality Walls', name: 'Cornetto', unit: '4 pcs', emoji: '🍦', basePrice: 180),
  Product(id: 'haldiram_soan_papdi_250g', familyId: 'haldiram_soan_papdi', categoryId: 'sweets_chocolates_icecream', brand: "Haldiram's", name: 'Soan Papdi', unit: '250 g', emoji: '🍬', basePrice: 95),
  Product(id: 'ferrero_rocher_4pc', familyId: 'ferrero_rocher', categoryId: 'sweets_chocolates_icecream', brand: 'Ferrero Rocher', name: 'Chocolate', unit: '4 pcs', emoji: '🍫', basePrice: 245),

  // Tea, Coffee & Beverages
  Product(id: 'tata_tea_gold_250g', familyId: 'tata_tea_gold', categoryId: 'tea_coffee_beverages', brand: 'Tata', name: 'Tea Gold', unit: '250 g', emoji: '🍵', basePrice: 140),
  Product(id: 'tata_tea_gold_1kg', familyId: 'tata_tea_gold', categoryId: 'tea_coffee_beverages', brand: 'Tata', name: 'Tea Gold', unit: '1 kg', emoji: '🍵', basePrice: 520),
  Product(id: 'nescafe_classic_50g', familyId: 'nescafe_classic', categoryId: 'tea_coffee_beverages', brand: 'Nescafe', name: 'Classic Coffee', unit: '50 g', emoji: '☕', basePrice: 165),
  Product(id: 'nescafe_classic_100g', familyId: 'nescafe_classic', categoryId: 'tea_coffee_beverages', brand: 'Nescafe', name: 'Classic Coffee', unit: '100 g', emoji: '☕', basePrice: 320),
  Product(id: 'real_mixed_fruit_juice_1l', familyId: 'real_mixed_fruit_juice', categoryId: 'tea_coffee_beverages', brand: 'Real', name: 'Mixed Fruit Juice', unit: '1 l', emoji: '🧃', basePrice: 110),
  Product(id: 'coca_cola_750ml', familyId: 'coca_cola', categoryId: 'tea_coffee_beverages', brand: 'Coca-Cola', name: 'Soft Drink', unit: '750 ml', emoji: '🥤', basePrice: 40),
  Product(id: 'coca_cola_1_25l', familyId: 'coca_cola', categoryId: 'tea_coffee_beverages', brand: 'Coca-Cola', name: 'Soft Drink', unit: '1.25 l', emoji: '🥤', basePrice: 60),
  Product(id: 'bisleri_water_1l', familyId: 'bisleri_water', categoryId: 'tea_coffee_beverages', brand: 'Bisleri', name: 'Packaged Drinking Water', unit: '1 l', emoji: '💧', basePrice: 20),
  Product(id: 'red_bull_250ml', familyId: 'red_bull', categoryId: 'tea_coffee_beverages', brand: 'Red Bull', name: 'Energy Drink', unit: '250 ml', emoji: '⚡', basePrice: 125),

  // Biscuits & Instant Food
  Product(id: 'parle_g_100g', familyId: 'parle_g', categoryId: 'biscuits_instant_food', brand: 'Parle-G', name: 'Glucose Biscuits', unit: '100 g', emoji: '🍪', basePrice: 10),
  Product(id: 'parle_g_250g', familyId: 'parle_g', categoryId: 'biscuits_instant_food', brand: 'Parle-G', name: 'Glucose Biscuits', unit: '250 g', emoji: '🍪', basePrice: 40),
  Product(id: 'britannia_good_day_100g', familyId: 'britannia_good_day', categoryId: 'biscuits_instant_food', brand: 'Britannia', name: 'Good Day Cookies', unit: '100 g', emoji: '🍪', basePrice: 30),
  Product(id: 'britannia_good_day_250g', familyId: 'britannia_good_day', categoryId: 'biscuits_instant_food', brand: 'Britannia', name: 'Good Day Cookies', unit: '250 g', emoji: '🍪', basePrice: 70),
  Product(id: 'maggi_noodles_70g', familyId: 'maggi_noodles', categoryId: 'biscuits_instant_food', brand: 'Maggi', name: '2-Minute Noodles', unit: '70 g', emoji: '🍜', basePrice: 14),
  Product(id: 'maggi_noodles_4pack', familyId: 'maggi_noodles', categoryId: 'biscuits_instant_food', brand: 'Maggi', name: '2-Minute Noodles', unit: 'pack of 4', emoji: '🍜', basePrice: 56),
  Product(id: 'knorr_soup_52g', familyId: 'knorr_soup', categoryId: 'biscuits_instant_food', brand: 'Knorr', name: 'Instant Soup', unit: '52 g', emoji: '🥣', basePrice: 45),
  Product(id: 'yippee_noodles_70g', familyId: 'yippee_noodles', categoryId: 'biscuits_instant_food', brand: 'Yippee', name: 'Magic Masala Noodles', unit: '70 g', emoji: '🍜', basePrice: 15),
  Product(id: 'yippee_noodles_4pack', familyId: 'yippee_noodles', categoryId: 'biscuits_instant_food', brand: 'Yippee', name: 'Magic Masala Noodles', unit: 'pack of 4', emoji: '🍜', basePrice: 58),

  // Household & Cleaning
  Product(id: 'surf_excel_matic_1l', familyId: 'surf_excel_matic', categoryId: 'household_cleaning', brand: 'Surf Excel', name: 'Matic Liquid Detergent', unit: '1 l', emoji: '🧴', basePrice: 220),
  Product(id: 'surf_excel_matic_2l', familyId: 'surf_excel_matic', categoryId: 'household_cleaning', brand: 'Surf Excel', name: 'Matic Liquid Detergent', unit: '2 l', emoji: '🧴', basePrice: 420),
  Product(id: 'vim_dishwash_gel_500ml', familyId: 'vim_dishwash_gel', categoryId: 'household_cleaning', brand: 'Vim', name: 'Dishwash Gel', unit: '500 ml', emoji: '🧽', basePrice: 105),
  Product(id: 'vim_dishwash_gel_750ml', familyId: 'vim_dishwash_gel', categoryId: 'household_cleaning', brand: 'Vim', name: 'Dishwash Gel', unit: '750 ml', emoji: '🧽', basePrice: 155),
  Product(id: 'harpic_toilet_cleaner_500ml', familyId: 'harpic_toilet_cleaner', categoryId: 'household_cleaning', brand: 'Harpic', name: 'Toilet Cleaner', unit: '500 ml', emoji: '🚽', basePrice: 99),
  Product(id: 'harpic_toilet_cleaner_1l', familyId: 'harpic_toilet_cleaner', categoryId: 'household_cleaning', brand: 'Harpic', name: 'Toilet Cleaner', unit: '1 l', emoji: '🚽', basePrice: 180),
  Product(id: 'good_knight_repellent_1pc', familyId: 'good_knight_repellent', categoryId: 'household_cleaning', brand: 'Good Knight', name: 'Mosquito Repellent Refill', unit: '1 pc', emoji: '🦟', basePrice: 65),
  Product(id: 'lizol_floor_cleaner_500ml', familyId: 'lizol_floor_cleaner', categoryId: 'household_cleaning', brand: 'Lizol', name: 'Floor Cleaner', unit: '500 ml', emoji: '🪣', basePrice: 95),
  Product(id: 'lizol_floor_cleaner_975ml', familyId: 'lizol_floor_cleaner', categoryId: 'household_cleaning', brand: 'Lizol', name: 'Floor Cleaner', unit: '975 ml', emoji: '🪣', basePrice: 175),

  // Personal Care
  Product(id: 'colgate_strong_teeth_150g', familyId: 'colgate_strong_teeth', categoryId: 'personal_care', brand: 'Colgate', name: 'Strong Teeth Toothpaste', unit: '150 g', emoji: '🪥', basePrice: 60),
  Product(id: 'colgate_strong_teeth_200g', familyId: 'colgate_strong_teeth', categoryId: 'personal_care', brand: 'Colgate', name: 'Strong Teeth Toothpaste', unit: '200 g', emoji: '🪥', basePrice: 85),
  Product(id: 'dove_soap_100g', familyId: 'dove_soap', categoryId: 'personal_care', brand: 'Dove', name: 'Beauty Bar', unit: '100 g', emoji: '🧼', basePrice: 55),
  Product(id: 'dove_soap_4pack', familyId: 'dove_soap', categoryId: 'personal_care', brand: 'Dove', name: 'Beauty Bar', unit: 'pack of 4', emoji: '🧼', basePrice: 210),
  Product(id: 'head_shoulders_shampoo_180ml', familyId: 'head_shoulders_shampoo', categoryId: 'personal_care', brand: 'Head & Shoulders', name: 'Anti-Dandruff Shampoo', unit: '180 ml', emoji: '🧴', basePrice: 175),
  Product(id: 'head_shoulders_shampoo_340ml', familyId: 'head_shoulders_shampoo', categoryId: 'personal_care', brand: 'Head & Shoulders', name: 'Anti-Dandruff Shampoo', unit: '340 ml', emoji: '🧴', basePrice: 320),
  Product(id: 'dettol_handwash_250ml', familyId: 'dettol_handwash', categoryId: 'personal_care', brand: 'Dettol', name: 'Hand Wash', unit: '250 ml', emoji: '🫧', basePrice: 99),
  Product(id: 'nivea_body_lotion_200ml', familyId: 'nivea_body_lotion', categoryId: 'personal_care', brand: 'Nivea', name: 'Body Lotion', unit: '200 ml', emoji: '🧴', basePrice: 199),
  Product(id: 'nivea_body_lotion_400ml', familyId: 'nivea_body_lotion', categoryId: 'personal_care', brand: 'Nivea', name: 'Body Lotion', unit: '400 ml', emoji: '🧴', basePrice: 349),

  // Baby, Pet & Home Essentials
  Product(id: 'pampers_diapers_20pc', familyId: 'pampers_diapers', categoryId: 'baby_pet_home', brand: 'Pampers', name: 'Baby Diapers', unit: 'pack of 20', emoji: '🍼', basePrice: 349),
  Product(id: 'pampers_diapers_44pc', familyId: 'pampers_diapers', categoryId: 'baby_pet_home', brand: 'Pampers', name: 'Baby Diapers', unit: 'pack of 44', emoji: '🍼', basePrice: 699),
  Product(id: 'cerelac_baby_cereal_300g', familyId: 'cerelac_baby_cereal', categoryId: 'baby_pet_home', brand: 'Cerelac', name: 'Baby Cereal', unit: '300 g', emoji: '🥣', basePrice: 245),
  Product(id: 'pedigree_dog_food_1kg', familyId: 'pedigree_dog_food', categoryId: 'baby_pet_home', brand: 'Pedigree', name: 'Adult Dog Food', unit: '1 kg', emoji: '🐶', basePrice: 220),
  Product(id: 'pedigree_dog_food_3kg', familyId: 'pedigree_dog_food', categoryId: 'baby_pet_home', brand: 'Pedigree', name: 'Adult Dog Food', unit: '3 kg', emoji: '🐶', basePrice: 610),
  Product(id: 'whiskas_cat_food_480g', familyId: 'whiskas_cat_food', categoryId: 'baby_pet_home', brand: 'Whiskas', name: 'Adult Cat Food', unit: '480 g', emoji: '🐱', basePrice: 210),
  Product(id: 'johnsons_baby_powder_200g', familyId: 'johnsons_baby_powder', categoryId: 'baby_pet_home', brand: "Johnson's", name: 'Baby Powder', unit: '200 g', emoji: '👶', basePrice: 145),
];

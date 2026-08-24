-- Replace Kori menu with items from "Kori Studio menu.pdf"
BEGIN;

-- Ensure categories exist / are updated (FK requires categories first)
INSERT INTO kori_menu_categories (slug, name, sort_order, note, style, is_active) VALUES
  ('breakfast', 'Breakfast', 10, 'Served 9AM–2PM', 'standard', true),
  ('toasties',  'Toasties',  20, NULL, 'standard', true),
  ('salads',    'Salads',    30, NULL, 'standard', true),
  ('burgers',   'Burgers',   40, NULL, 'standard', true),
  ('soups',     'Soups',     45, NULL, 'standard', true),
  ('mains',     'Mains & Grill', 50, 'Mains come with a choice of sadza, rice or chips', 'standard', true),
  ('pizza',     'Pizza',     60, NULL, 'standard', true),
  ('pasta',     'Pasta',     70, NULL, 'standard', true),
  ('indian',    'Indian Feast', 75, 'Set menu', 'standard', true),
  ('feasts',    'Fire & Feast', 80, 'Thu–Sun', 'standard', true),
  ('desserts',  'Desserts',  90, 'Ask for our selection of freshly baked cakes and pastries', 'standard', true),
  ('high-tea',  'High Tea',  95, 'Every Monday to Wednesday · 11:00–16:00 · No booking required', 'standard', true),
  ('drinks',    'Drinks',   100, NULL, 'standard', true)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  sort_order = EXCLUDED.sort_order,
  note = EXCLUDED.note,
  style = EXCLUDED.style,
  is_active = EXCLUDED.is_active;

DELETE FROM kori_menu_categories
WHERE slug NOT IN (
  'breakfast','toasties','salads','burgers','soups','mains','pizza','pasta',
  'indian','feasts','desserts','high-tea','drinks'
);

DELETE FROM kori_menu_items;

-- ── Breakfast ──────────────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('breakfast', NULL, 'Eggs Your Way', 'Scrambled, poached or fried eggs with toast and bacon', 5, 'standard', NULL, true, 10),
('breakfast', NULL, 'Mini Breakfast', '2 eggs, bacon, fried tomatoes, hash browns and toast', 6, 'standard', NULL, true, 20),
('breakfast', NULL, 'Kōri Breakfast', '2 eggs, bacon, beans, sausage, mushroom, tomatoes and toast', 12, 'standard', NULL, true, 30),
('breakfast', NULL, 'Breakfast Burrito', 'Breakfast the Mexican way, with a delicious chipotle sauce', 10, 'standard', NULL, true, 40),
('breakfast', NULL, 'Smashed Avo', 'Smashed avo on toast, eggs your way and pickled onion (seasonal)', 8, 'standard', NULL, true, 50),
('breakfast', NULL, 'Eggs Benedict', 'On toast, with baby spinach, poached eggs and homemade hollandaise sauce', 8, 'standard', NULL, true, 60),
('breakfast', NULL, 'Chilli Eggs', 'Chilli eggs and hash browns', 7, 'standard', NULL, true, 70),
('breakfast', NULL, '3-Egg Omelette', 'Pick 3: tomatoes, onion, bell peppers, spinach, chopped bacon, chopped sausage, cheese, mushrooms', 7, 'standard', NULL, true, 80),
('breakfast', NULL, 'Breakfast Bagel', 'Toasted bagel, eggs, bacon and melted cheese', 8, 'standard', NULL, true, 90),
('breakfast', NULL, 'French Toast', 'Sweet bread in an egg custard with mascarpone and berries', 9, 'standard', NULL, true, 100),
('breakfast', NULL, 'Toasted ''Nana Loaf', 'With caramelised bananas and maple whipped cream', 7, 'standard', NULL, true, 110),
('breakfast', NULL, 'Yoghurt Bowl', 'Greek yoghurt parfait with fruits and berries', 6, 'standard', NULL, true, 120),
('breakfast', 'addons', 'Extra Bacon', NULL, 2, 'compact', NULL, true, 200),
('breakfast', 'addons', 'Smoked Salmon', NULL, 4, 'compact', NULL, true, 210),
('breakfast', 'addons', 'Sourdough Bread', NULL, 1, 'compact', NULL, true, 220),
('breakfast', 'addons', 'Croissant', NULL, 2, 'compact', NULL, true, 230);

-- ── Toasties ───────────────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('toasties', NULL, 'Chicken Mayo', 'Chicken mayo on toast', 7, 'standard', NULL, true, 10),
('toasties', NULL, 'Chicken Avo Club', 'Grilled chicken, sliced avo, cabbage slaw, pickles and house mayo', 8, 'standard', NULL, true, 20),
('toasties', NULL, 'Crispy Chicken Bagel', 'Glazed crispy chicken, cabbage slaw, pickles and house mayo', 10, 'standard', NULL, true, 30),
('toasties', NULL, 'Steak, Cheese, Onion', 'Steak strips, melted cheddar cheese, grilled onion on toast', 11, 'standard', NULL, true, 40),
('toasties', NULL, 'Falafel Wrap', 'Crispy falafel with tzatziki, chopped lettuce and onion on a tortilla wrap', 10, 'standard', NULL, true, 50),
('toasties', NULL, 'Halloumi Avo', 'Halloumi, smashed avo and grilled tomato on toast', 10, 'standard', NULL, true, 60),
('toasties', NULL, 'Tuna Melt', 'Tuna salad, melted cheese on toast', 9, 'standard', NULL, true, 70);

-- ── Salads ─────────────────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('salads', NULL, 'Chicken Caesar', 'Speaks for itself, with a deliciously soft grilled chicken', 12, 'standard', NULL, true, 10),
('salads', NULL, 'Grilled Chicken', 'Grilled chicken, avo cubes, cherry tomatoes, cucumber, artisan salad', 12, 'standard', NULL, true, 20),
('salads', NULL, 'Butternut Couscous', 'Roasted butternut with crumbed feta, on a bed of couscous and rucola', 10, 'standard', NULL, true, 30),
('salads', NULL, 'Beetroot Rucola', 'Beetroot, chickpeas, arugula, feta and walnut', 10, 'standard', NULL, true, 40),
('salads', NULL, 'Greek Salad', 'With cucumber, tomatoes, olives and feta', 12, 'standard', NULL, true, 50),
('salads', NULL, 'Falafel Bowl', 'Homemade falafel with hummus and tzatziki on a mix of lettuce, cucumber and red cabbage', 12, 'standard', NULL, true, 60);

-- ── Burgers ────────────────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('burgers', NULL, 'Kōri Burger', 'Burger patty, cheese, lettuce and tomato — then add your options. Extras: cheese, double patty, caramelised onion, mushrooms, bacon', 10, 'standard', NULL, true, 10),
('burgers', NULL, 'Crispy Chicken', 'Crispy chicken, cabbage slaw, pickles', 12, 'standard', NULL, true, 20),
('burgers', NULL, 'Peri-Peri Chicken', 'Grilled chicken burger with peri-peri sauce', 12, 'standard', NULL, true, 30),
('burgers', NULL, 'Chicken Milanese', 'Crispy breaded chicken breast with lettuce, tomato, cheese and creamy mayo', 10, 'standard', NULL, true, 40),
('burgers', NULL, 'FAB Burger', 'Feta, avocado and bacon', 14, 'standard', NULL, true, 50);

-- ── Soups ──────────────────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('soups', NULL, 'Creamy Chicken Mushroom', NULL, 10, 'standard', NULL, true, 10),
('soups', NULL, 'Butternut', NULL, 8, 'standard', NULL, true, 20),
('soups', NULL, 'Tomato', NULL, 7, 'standard', NULL, true, 30);

-- ── Mains & Grill ──────────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('mains', NULL, 'Lamb Chops', 'Grilled garlic and herb lamb chops, sautéed carrots with mash and cranberry sauce', 18, 'standard', NULL, true, 10),
('mains', NULL, '¼ Grilled Chicken', 'Flame grilled chicken, available in lemon-herb or BBQ', 9, 'standard', NULL, true, 20),
('mains', NULL, '½ Grilled Chicken', 'Flame grilled chicken, available in lemon-herb or BBQ', 14, 'standard', NULL, true, 30),
('mains', NULL, 'Chicken Schnitzel', 'With mushroom sauce or tartar sauce', 12, 'standard', NULL, true, 40),
('mains', NULL, 'BBQ Ribs (Half Rack)', NULL, 19, 'standard', NULL, true, 50),
('mains', NULL, 'BBQ Ribs (Full Rack)', NULL, 27, 'standard', NULL, true, 60),
('mains', NULL, 'Grilled Fish', 'Grilled tilapia with lemon and herb. Also available battered', 11, 'standard', NULL, true, 70),
('mains', NULL, 'Steak, Egg & Chips', 'T-bone steak, fried egg and chips', 18, 'standard', NULL, true, 80),
('mains', NULL, 'Beef Meatballs', 'Meatballs in gravy with mash, sautéed carrots and cranberry sauce', 13, 'standard', NULL, true, 90),
('mains', NULL, 'Slow-Braised Beef', 'Braised beef with carrots, onion and mash', 13, 'standard', NULL, true, 100),
('mains', NULL, 'Chicken Wings', '6× chicken wings with fries', 14, 'standard', NULL, true, 110),
('mains', 'sides', 'Fries', NULL, 2, 'compact', NULL, true, 10),
('mains', 'sides', 'Sweet Potato Fries', NULL, 3, 'compact', NULL, true, 20),
('mains', 'sides', 'Rice', NULL, 2, 'compact', NULL, true, 30),
('mains', 'sides', 'Fried Rice', NULL, 3, 'compact', NULL, true, 40),
('mains', 'sides', 'Sadza', NULL, 1, 'compact', NULL, true, 50),
('mains', 'sides', 'Mashed Potato', NULL, 2, 'compact', NULL, true, 60),
('mains', 'sides', 'Grilled Veggies', NULL, 2, 'compact', NULL, true, 70),
('mains', 'sides', 'Side Salad', NULL, 2, 'compact', NULL, true, 80),
('mains', 'sides', 'Onion Rings', NULL, 3, 'compact', NULL, true, 90),
('mains', 'sides', 'Coleslaw', NULL, 2, 'compact', NULL, true, 100),
('mains', 'sides', 'Cabbage Slaw', NULL, 2, 'compact', NULL, true, 110),
('mains', 'sides', 'Garlic Bread', NULL, 4, 'compact', NULL, true, 120);

-- ── Pizza ──────────────────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('pizza', NULL, 'Margherita', NULL, 10, 'standard', NULL, true, 10),
('pizza', NULL, 'Pepperoni', NULL, 12, 'standard', NULL, true, 20),
('pizza', NULL, 'Sticky Chicken', NULL, 12, 'standard', NULL, true, 30),
('pizza', NULL, 'Peri-Peri Chicken', NULL, 12, 'standard', NULL, true, 40),
('pizza', NULL, 'Chicken Mushroom', NULL, 13, 'standard', NULL, true, 50),
('pizza', NULL, 'Philly Cheesesteak', NULL, 15, 'standard', NULL, true, 60),
('pizza', NULL, 'Feta, Bacon & Avo', NULL, 15, 'standard', NULL, true, 70),
('pizza', NULL, 'Vegetarian', NULL, 10, 'standard', NULL, true, 80);

-- ── Pasta ──────────────────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('pasta', NULL, 'Pesto Pasta (Chicken)', 'Homemade pesto, served with grilled chicken', 12, 'standard', NULL, true, 10),
('pasta', NULL, 'Pesto Pasta (Vegetarian)', 'Homemade pesto, vegetarian option', 10, 'standard', NULL, true, 20),
('pasta', NULL, 'Marinara', 'Marinara with grilled chicken or meatballs', 12, 'standard', NULL, true, 30),
('pasta', NULL, 'Alfredo', 'Creamy Parmesan Alfredo', 11, 'standard', NULL, true, 40),
('pasta', NULL, 'Chicken Alfredo', 'Creamy Parmesan Alfredo with chicken', 14, 'standard', NULL, true, 50),
('pasta', NULL, 'Bolognese', 'Spaghetti tossed in a rich, slow-cooked beef Bolognese sauce', 11, 'standard', NULL, true, 60);

-- ── Indian Feast ───────────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('indian', NULL, 'Indian Feast Set Menu', 'Starter: papadams with 3 chutneys. Choose 1 main — Butter Chicken (mild, slightly sweet tomato butter gravy) or Chicken Korma (almond yogurt cream with cardamom, cinnamon & cashews; also available with lamb). Served with plain basmati rice, butter naan (garlic or plain option), raita, mixed pickle and green salad.', 22, 'standard', NULL, true, 10);

-- ── Fire & Feast ───────────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('feasts', NULL, 'Family Braai Pack', 'Serves 4–6 · Flame-grilled chicken, ribs, boerewors, wings, sadza, grilled veg, coleslaw, relish and garlic bread', 70, 'standard', NULL, true, 10),
('feasts', NULL, 'Kori Chisanyama', 'Serves 2–4 · Steak strips, boerewors, flame-grilled chicken, sadza, chakalaka, relish, roasted veg', 40, 'standard', NULL, true, 20),
('feasts', NULL, 'Kori Feast Board', 'Serves 4 · Ribs, crispy chicken strips, chicken skewers, grilled fish, couscous salad, sweet potato fries, garlic bread and dessert bites', 60, 'standard', NULL, true, 30);

-- ── Desserts ───────────────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('desserts', NULL, 'Basque Cheesecake', NULL, 6, 'standard', NULL, true, 10),
('desserts', NULL, 'Brownie & Ice Cream', NULL, 5, 'standard', NULL, true, 20),
('desserts', NULL, 'Malva & Custard', NULL, 4, 'standard', NULL, true, 30),
('desserts', NULL, 'Crème Brûlée', NULL, 5, 'standard', NULL, true, 40),
('desserts', NULL, 'Ice Cream Trio', NULL, 5, 'standard', NULL, true, 50),
('desserts', NULL, 'Tiramisu', NULL, 8, 'standard', NULL, true, 60),
('desserts', NULL, 'Waffles & Ice Cream', NULL, 5, 'standard', NULL, true, 70),
('desserts', NULL, 'Chocolate Mousse', NULL, 6, 'standard', NULL, true, 80);

-- ── High Tea ───────────────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('high-tea', NULL, 'Kori High Tea (for 2)', 'Savoury: mini chicken & mayo sandwiches, vegetable quiche, samosas, mini sausage rolls, cucumber & cream cheese canapés, scones with savoury butter. Sweet: vanilla scones, mini chocolate cupcakes, carrot cake, doughnuts and fresh fruit, chef''s special. Refreshments: choice of 3 teas (rooibos, five roses, mint & ginger, green tea) plus lemon & mint water.', 36, 'standard', NULL, true, 10);

-- ── Drinks: Hot ────────────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('drinks', 'hot', 'Espresso (Single)', NULL, 1, 'compact', NULL, true, 10),
('drinks', 'hot', 'Espresso (Double)', NULL, 2, 'compact', NULL, true, 20),
('drinks', 'hot', 'Americano', NULL, 2, 'compact', NULL, true, 30),
('drinks', 'hot', 'Cappuccino', NULL, 3, 'compact', NULL, true, 40),
('drinks', 'hot', 'Cafe Latte', NULL, 3, 'compact', NULL, true, 50),
('drinks', 'hot', 'Flat White', NULL, 3, 'compact', NULL, true, 60),
('drinks', 'hot', 'Cortado', NULL, 3, 'compact', NULL, true, 70),
('drinks', 'hot', 'Mocha', NULL, 4, 'compact', NULL, true, 80),
('drinks', 'hot', 'Hot Chocolate', NULL, 3, 'compact', NULL, true, 90),
('drinks', 'hot', 'White Hot Chocolate', NULL, 4, 'compact', NULL, true, 100),
('drinks', 'hot', 'Chai Latte', NULL, 3, 'compact', NULL, true, 110),
('drinks', 'hot', 'Spiced Chai', NULL, 3, 'compact', NULL, true, 120),
('drinks', 'hot', 'Coconut Matcha', NULL, 4, 'compact', NULL, true, 130),
('drinks', 'hot', 'Red Espresso', NULL, 3, 'compact', NULL, true, 140),
('drinks', 'hot', 'Add Syrup', 'Vanilla, caramel, hazelnut or salted caramel', 1, 'compact', NULL, true, 150);

-- ── Drinks: Tea ────────────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('drinks', 'tea', 'Rooibos', NULL, 2, 'pill', 'Tea', true, 10),
('drinks', 'tea', 'Five Roses', NULL, 2, 'pill', 'Tea', true, 20),
('drinks', 'tea', 'Mint', NULL, 2, 'pill', 'Tea', true, 30),
('drinks', 'tea', 'Fresh Ginger & Orange', NULL, 2, 'pill', 'Tea', true, 40);

-- ── Drinks: Iced ───────────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('drinks', 'iced', 'Iced Americano', NULL, 2, 'compact', NULL, true, 10),
('drinks', 'iced', 'Iced Latte', NULL, 3, 'compact', NULL, true, 20),
('drinks', 'iced', 'Iced Mocha', NULL, 4, 'compact', NULL, true, 30),
('drinks', 'iced', 'Iced Chocolate', NULL, 3, 'compact', NULL, true, 40),
('drinks', 'iced', 'White Choc', NULL, 4, 'compact', NULL, true, 50),
('drinks', 'iced', 'Iced Chai Latte', NULL, 3, 'compact', NULL, true, 60),
('drinks', 'iced', 'Iced Spiced Chai', NULL, 3, 'compact', NULL, true, 70),
('drinks', 'iced', 'Coconut Matcha', NULL, 4, 'compact', NULL, true, 80);

-- ── Drinks: Iced Teas ──────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('drinks', 'iced_tea', 'Berry', NULL, 3, 'pill', 'Iced Teas', true, 10),
('drinks', 'iced_tea', 'Peach', NULL, 3, 'pill', 'Iced Teas', true, 20),
('drinks', 'iced_tea', 'Lemon', NULL, 3, 'pill', 'Iced Teas', true, 30),
('drinks', 'iced_tea', 'Rooibos', NULL, 3, 'pill', 'Iced Teas', true, 40);

-- ── Drinks: Soft ───────────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('drinks', 'soft', 'Soft Drink', 'Various flavours', 2, 'compact', NULL, true, 10),
('drinks', 'soft', 'Flavoured Water', NULL, 2, 'compact', NULL, true, 20),
('drinks', 'soft', '100% Juice', NULL, 3, 'compact', NULL, true, 30);

-- ── Drinks: Fresh Juices ───────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('drinks', 'juice', 'Apple', NULL, 5, 'pill', 'Fresh Juices', true, 10),
('drinks', 'juice', 'Pineapple', NULL, 5, 'pill', 'Fresh Juices', true, 20),
('drinks', 'juice', 'Orange', NULL, 5, 'pill', 'Fresh Juices', true, 30),
('drinks', 'juice', 'Mix', NULL, 5, 'pill', 'Fresh Juices', true, 40),
('drinks', 'juice', 'Add Ginger', NULL, 1, 'pill', 'Fresh Juices', true, 50);

-- ── Drinks: Freezos ────────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('drinks', 'freezo', 'Coffee', NULL, 4, 'pill', 'Freezos', true, 10),
('drinks', 'freezo', 'Mango', NULL, 4, 'pill', 'Freezos', true, 20),
('drinks', 'freezo', 'Lemon', NULL, 4, 'pill', 'Freezos', true, 30),
('drinks', 'freezo', 'Peach', NULL, 4, 'pill', 'Freezos', true, 40),
('drinks', 'freezo', 'Berry', NULL, 4, 'pill', 'Freezos', true, 50),
('drinks', 'freezo', 'Passion Fruit', NULL, 4, 'pill', 'Freezos', true, 60),
('drinks', 'freezo', 'Mocha', NULL, 4, 'pill', 'Freezos', true, 70);

-- ── Drinks: Smoothies ──────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('drinks', 'smoothie', 'Mixed Berry', NULL, 5, 'pill', 'Smoothies', true, 10),
('drinks', 'smoothie', 'Strawberry', NULL, 5, 'pill', 'Smoothies', true, 20),
('drinks', 'smoothie', 'Banana PB', NULL, 5, 'pill', 'Smoothies', true, 30),
('drinks', 'smoothie', 'Greens', NULL, 5, 'pill', 'Smoothies', true, 40),
('drinks', 'smoothie', 'Choc Espresso', NULL, 5, 'pill', 'Smoothies', true, 50);

-- ── Drinks: Milkshakes ─────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('drinks', 'milkshake', 'Strawberry', NULL, 5, 'pill', 'Milkshakes', true, 10),
('drinks', 'milkshake', 'Chocolate', NULL, 5, 'pill', 'Milkshakes', true, 20),
('drinks', 'milkshake', 'Vanilla', NULL, 5, 'pill', 'Milkshakes', true, 30),
('drinks', 'milkshake', 'Blueberry', NULL, 5, 'pill', 'Milkshakes', true, 40),
('drinks', 'milkshake', 'Banana', NULL, 5, 'pill', 'Milkshakes', true, 50),
('drinks', 'milkshake', 'Coffee', NULL, 5, 'pill', 'Milkshakes', true, 60),
('drinks', 'milkshake', 'Mocha', NULL, 5, 'pill', 'Milkshakes', true, 70);

-- ── Drinks: Mocktails ──────────────────────────────────────────────────────
INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, pill_group, available, sort_order) VALUES
('drinks', 'mocktail', 'Strawberry Daiquiri', NULL, 5, 'pill', 'Mocktails', true, 10),
('drinks', 'mocktail', 'Mojito (Original)', NULL, 5, 'pill', 'Mocktails', true, 20),
('drinks', 'mocktail', 'Mojito (Strawberry)', NULL, 5, 'pill', 'Mocktails', true, 30),
('drinks', 'mocktail', 'Mojito (Blueberry)', NULL, 5, 'pill', 'Mocktails', true, 40),
('drinks', 'mocktail', 'Piña Colada', NULL, 5, 'pill', 'Mocktails', true, 50),
('drinks', 'mocktail', 'Sex on the Beach', NULL, 5, 'pill', 'Mocktails', true, 60),
('drinks', 'mocktail', 'Tequila Sunrise', NULL, 5, 'pill', 'Mocktails', true, 70),
('drinks', 'mocktail', 'Malawi Shandy', NULL, 5, 'pill', 'Mocktails', true, 80),
('drinks', 'mocktail', 'Blue Lagoon', NULL, 5, 'pill', 'Mocktails', true, 90),
('drinks', 'mocktail', 'Rock Shandy', NULL, 5, 'pill', 'Mocktails', true, 100),
('drinks', 'mocktail', 'Steelworks', NULL, 5, 'pill', 'Mocktails', true, 110);

COMMIT;

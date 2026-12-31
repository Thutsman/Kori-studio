-- Food menu from "Kori_Menu_festive_season.pdf", with choices from the tick box menu. Applied 31 Dec 2026.
-- The previous menu is in kori_backup.menu_*_before_festive.
-- Drinks are identical on the PDF and the current menu, so they are left alone.
-- The 'salads' section keeps its slug (the homepage links to menu.html#salads) but is renamed Light Meals.
BEGIN;

CREATE TABLE kori_backup.menu_categories_before_festive AS TABLE kori_menu_categories;
CREATE TABLE kori_backup.menu_items_before_festive AS TABLE kori_menu_items;

DELETE FROM kori_menu_items WHERE category_slug <> 'drinks';
DELETE FROM kori_menu_categories WHERE slug IN ('toasties', 'soups', 'indian');

UPDATE kori_menu_categories SET name = 'Light Meals', sort_order = 20 WHERE slug = 'salads';
UPDATE kori_menu_categories SET note = 'Extras: cheese, double patty, caramelised onion, bacon' WHERE slug = 'burgers';
UPDATE kori_menu_categories SET note = 'Choice of sadza, rice or chips' WHERE slug = 'mains';
UPDATE kori_menu_categories SET note = NULL WHERE slug = 'desserts';
UPDATE kori_menu_categories SET note = 'Monday to Wednesday · 11:00–16:00 · Booking required' WHERE slug = 'high-tea';

INSERT INTO kori_menu_items (category_slug, subcategory, name, description, price, display_type, sort_order) VALUES
('breakfast', NULL, 'Kōri Breakfast', '2 eggs, bacon, beans, sausage, Lyonnaise potatoes, tomatoes and toast. Eggs fried, scrambled, poached or boiled', 12, 'standard', 10),
('breakfast', NULL, 'Mini Breakfast', '2 eggs, bacon, fried tomatoes, hash browns and toast. Eggs fried, scrambled, poached or boiled', 6, 'standard', 20),
('breakfast', NULL, 'Breakfast Burrito', 'Scrambled eggs, bacon, cheese and tomato in a toasted tortilla wrap', 8, 'standard', 30),
('breakfast', NULL, '3-Egg Omelette (v)', 'Pick 3: tomatoes, onion, bell peppers, bacon, cheese, mushrooms', 7, 'standard', 40),

('salads', NULL, 'Loaded Fries, Plain (v)', NULL, 6, 'standard', 10),
('salads', NULL, 'Loaded Fries', 'With chicken, chopped sausage and bacon', 10, 'standard', 20),
('salads', NULL, 'Grilled Chicken Salad', 'Grilled chicken, avo cubes, cherry tomatoes, cucumber', 12, 'standard', 30),
('salads', NULL, 'Greek Salad (v)', 'With cucumber, tomatoes, olives and feta', 12, 'standard', 40),
('salads', NULL, 'Steak, Cheese & Onion Toastie', NULL, 11, 'standard', 50),
('salads', NULL, 'Chicken Mayo Toastie', NULL, 9, 'standard', 60),

('burgers', NULL, 'Kōri Burger', 'Beef patty, cheese, lettuce and tomato', 11, 'standard', 10),
('burgers', NULL, 'Chicken Milanese', 'Crispy breaded chicken breast, lettuce, tomato, cheese and creamy mayo', 12, 'standard', 20),
('burgers', NULL, 'Crispy Chicken', 'Crispy chicken, cabbage slaw, pickles', 13, 'standard', 30),
('burgers', NULL, 'Peri-Peri Chicken', 'Peri-peri chicken breast, cabbage slaw, lettuce and tomato. Mild, medium or hot', 12, 'standard', 40),

('pizza', NULL, 'Sticky Chicken', NULL, 12, 'standard', 10),
('pizza', NULL, 'Chicken Mushroom', NULL, 13, 'standard', 20),
('pizza', NULL, 'Pepperoni', NULL, 12, 'standard', 30),
('pizza', NULL, 'Philly Cheesesteak', NULL, 15, 'standard', 40),
('pizza', NULL, 'Margherita (v)', NULL, 10, 'standard', 50),

('pasta', NULL, 'Chicken Alfredo', 'Creamy Parmesan Alfredo with grilled chicken', 14, 'standard', 10),
('pasta', NULL, 'Alfredo without Chicken (v)', NULL, 11, 'standard', 20),
('pasta', NULL, 'Pesto Chicken', 'Homemade pesto with grilled chicken', 12, 'standard', 30),
('pasta', NULL, 'Pesto Vegetarian (v)', NULL, 10, 'standard', 40),
('pasta', NULL, 'Bolognese', 'Spaghetti in a rich, slow-cooked beef sauce', 11, 'standard', 50),

('mains', NULL, 'Steak, Egg & Chips', 'Marinated T-bone steak, fried egg and chips. Rare to well done', 18, 'standard', 10),
('mains', NULL, 'BBQ Ribs (Half Rack)', 'With fries and coleslaw', 19, 'standard', 20),
('mains', NULL, 'BBQ Ribs (Full Rack)', 'With fries and coleslaw', 27, 'standard', 30),
('mains', NULL, 'Lamb Chops', 'Grilled garlic and herb lamb chops. Rare to well done', 18, 'standard', 40),
('mains', NULL, 'Chicken Schnitzel', 'With mushroom sauce', 12, 'standard', 50),
('mains', NULL, 'Grilled Chicken (Quarter)', 'Lemon-herb, BBQ or peri-peri (mild, medium or hot)', 9, 'standard', 60),
('mains', NULL, 'Grilled Chicken (Half)', 'Lemon-herb, BBQ or peri-peri (mild, medium or hot)', 14, 'standard', 70),
('mains', NULL, 'Grilled Chicken (Full)', 'Lemon-herb, BBQ or peri-peri (mild, medium or hot)', 18, 'standard', 80),
('mains', NULL, 'Chicken Wings', '6 chicken wings with fries. Lemon-herb, BBQ or peri-peri (mild, medium or hot)', 14, 'standard', 90),
('mains', NULL, 'Butter Chicken', 'Creamy tomato butter curry, with rice or naan', 14, 'standard', 100),
('mains', NULL, 'Grilled Fish', 'Fish of the day with lemon and herb', 11, 'standard', 110),
('mains', NULL, 'Battered Fish', 'Golden battered fish fillet with lemon', 12, 'standard', 120),
('mains', NULL, 'Beef Meatballs', 'Meatballs in gravy with mash', 13, 'standard', 130),
('mains', NULL, 'Slow-Braised Beef', 'Tender topside in rich gravy with mash', 13, 'standard', 140),
('mains', 'sides', 'Fries', NULL, 2, 'compact', 10),
('mains', 'sides', 'Sweet Potato Fries', NULL, 3, 'compact', 20),
('mains', 'sides', 'Rice', NULL, 2, 'compact', 30),
('mains', 'sides', 'Mash', NULL, 2, 'compact', 40),
('mains', 'sides', 'Grilled Veg', NULL, 2, 'compact', 50),
('mains', 'sides', 'Sadza', NULL, 1, 'compact', 60),
('mains', 'sides', 'Fried Rice', NULL, 3, 'compact', 70),
('mains', 'sides', 'Side Salad', NULL, 2, 'compact', 80),
('mains', 'sides', 'Coleslaw', NULL, 2, 'compact', 90),

('feasts', NULL, 'Family Braai Pack', 'Serves 4–6 · Flame-grilled chicken, ribs, wings, boerewors, sadza, grilled veg and coleslaw. Chicken: lemon-herb, BBQ or peri-peri', 70, 'standard', 10),
('feasts', NULL, 'Kōri Chisanyama', 'Serves 2–4 · Steak strips, boerewors, flame-grilled chicken, sadza, chakalaka and relish. Chicken: lemon-herb, BBQ or peri-peri', 40, 'standard', 20),

('desserts', NULL, 'Waffles & Ice Cream', NULL, 5, 'standard', 10),
('desserts', NULL, 'Chocolate Cake', NULL, 5, 'standard', 30),
('desserts', NULL, 'Chilled Cheesecake', NULL, 6, 'standard', 40),
('desserts', NULL, 'Ice Cream Trio', '3 flavours', 5, 'standard', 20),

('high-tea', NULL, 'High Tea for 2', 'Savoury: mini chicken and mayo sandwiches, vegetable quiche, samosas, mini sausage rolls, cucumber & cream cheese canapés, scones with savoury butter. Sweet: vanilla scones, mini chocolate cupcakes, carrot cake, doughnuts and fresh fruit, chef’s special. Choose 3 teas: rooibos, Five Roses, mint & ginger, green tea. Served with lemon & mint water.', 36, 'standard', 10);

COMMIT;

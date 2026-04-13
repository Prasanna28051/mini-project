/*
  # Create Products Table for Conversational Product Recommendation

  ## Summary
  Creates the core products table to power the AI-driven product recommendation chatbot.
  Covers 5 categories: mobiles, laptops, tablets, headphones, earphones with realistic
  Indian market pricing and specs.

  ## Tables
  - `products`: Stores all product information with specs as JSONB

  ## Columns
  - id: UUID primary key
  - category: Product category (mobile, laptop, tablet, headphone, earphone)
  - name: Product name
  - brand: Brand name
  - price: Price in INR (₹)
  - rating: Star rating (1.0 - 5.0)
  - description: Short product description
  - image_url: Pexels stock photo URL
  - specs: JSONB object with technical specifications
  - segment: Price segment (budget, mid-range, premium, flagship)
  - created_at: Record timestamp

  ## Security
  - RLS enabled with public read access (product catalog is public data)
*/

CREATE TABLE IF NOT EXISTS products (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  category text NOT NULL CHECK (category IN ('mobile', 'laptop', 'tablet', 'headphone', 'earphone')),
  name text NOT NULL,
  brand text NOT NULL,
  price integer NOT NULL,
  rating decimal(2,1) NOT NULL CHECK (rating >= 1.0 AND rating <= 5.0),
  description text NOT NULL,
  image_url text NOT NULL,
  specs jsonb DEFAULT '{}',
  segment text NOT NULL CHECK (segment IN ('budget', 'mid-range', 'premium', 'flagship')),
  created_at timestamptz DEFAULT now()
);

ALTER TABLE products ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Products are publicly readable"
  ON products
  FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE INDEX IF NOT EXISTS idx_products_category ON products(category);
CREATE INDEX IF NOT EXISTS idx_products_brand ON products(brand);
CREATE INDEX IF NOT EXISTS idx_products_price ON products(price);
CREATE INDEX IF NOT EXISTS idx_products_segment ON products(segment);

-- =============================================
-- SEED: MOBILES (₹10,000 - ₹2,00,000)
-- =============================================

INSERT INTO products (category, name, brand, price, rating, description, image_url, specs, segment) VALUES

-- Budget Mobiles (10k-20k)
('mobile', 'Redmi 12 5G', 'Xiaomi', 12999, 4.1,
 'Great budget 5G phone with Snapdragon 4 Gen 2, 50MP camera, and 5000mAh battery. Perfect for everyday use.',
 'https://images.pexels.com/photos/699122/pexels-photo-699122.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Snapdragon 4 Gen 2", "ram": "4GB", "storage": "128GB", "camera": "50MP + 8MP + 2MP", "battery": "5000mAh", "display": "6.79\" FHD+ 90Hz", "os": "Android 13", "5g": true}',
 'budget'),

('mobile', 'Vivo Y56 5G', 'Vivo', 15999, 4.0,
 'Slim 5G smartphone with a 64MP triple camera, 44W fast charging, and MediaTek Dimensity 700 chipset.',
 'https://images.pexels.com/photos/1092644/pexels-photo-1092644.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "MediaTek Dimensity 700", "ram": "8GB", "storage": "128GB", "camera": "64MP + 2MP + 2MP", "battery": "5000mAh", "display": "6.58\" FHD+ 60Hz", "os": "Android 13", "5g": true}',
 'budget'),

('mobile', 'Samsung Galaxy M14 5G', 'Samsung', 13999, 4.0,
 'Long-lasting 6000mAh battery beast with Exynos 1330, reliable performance, and Samsung''s trusted software ecosystem.',
 'https://images.pexels.com/photos/404280/pexels-photo-404280.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Exynos 1330", "ram": "4GB", "storage": "128GB", "camera": "50MP + 2MP + 2MP", "battery": "6000mAh", "display": "6.6\" FHD+ 90Hz", "os": "Android 13 (One UI Core 5.1)", "5g": true}',
 'budget'),

('mobile', 'OnePlus Nord CE 3 Lite', 'OnePlus', 19999, 4.2,
 'Value-packed 5G phone with Snapdragon 695, 108MP camera, and 67W SUPERVOOC charging — outstanding for the price.',
 'https://images.pexels.com/photos/1279107/pexels-photo-1279107.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Snapdragon 695", "ram": "8GB", "storage": "128GB", "camera": "108MP + 2MP + 2MP", "battery": "5000mAh", "display": "6.72\" FHD+ 120Hz", "os": "Android 13 (OxygenOS 13.1)", "5g": true}',
 'budget'),

-- Mid-range Mobiles (20k-55k)
('mobile', 'Samsung Galaxy A54 5G', 'Samsung', 38999, 4.4,
 'Stunning 120Hz AMOLED display, IP67 waterproofing, 50MP OIS camera, and 5 years of Samsung OS upgrades.',
 'https://images.pexels.com/photos/699122/pexels-photo-699122.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Exynos 1380", "ram": "8GB", "storage": "128GB", "camera": "50MP OIS + 12MP + 5MP", "battery": "5000mAh", "display": "6.4\" FHD+ AMOLED 120Hz", "os": "Android 14 (One UI 6.1)", "5g": true, "waterproof": "IP67"}',
 'mid-range'),

('mobile', 'OnePlus Nord 3 5G', 'OnePlus', 33999, 4.5,
 'Powered by MediaTek Dimensity 9000, 80W SUPERVOOC charging, and a vibrant 120Hz AMOLED — exceptional performance for the price.',
 'https://images.pexels.com/photos/1092644/pexels-photo-1092644.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "MediaTek Dimensity 9000", "ram": "8GB", "storage": "128GB", "camera": "50MP OIS + 8MP + 2MP", "battery": "5000mAh", "display": "6.74\" FHD+ AMOLED 120Hz", "os": "Android 13 (OxygenOS 13.1)", "5g": true}',
 'mid-range'),

('mobile', 'Xiaomi 13 Lite', 'Xiaomi', 26999, 4.3,
 'Ultra-slim design with Leica-inspired 50MP cameras, Snapdragon 7 Gen 1, and 67W HyperCharge. Style meets performance.',
 'https://images.pexels.com/photos/404280/pexels-photo-404280.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Snapdragon 7 Gen 1", "ram": "8GB", "storage": "256GB", "camera": "50MP OIS + 8MP + 2MP", "battery": "4500mAh", "display": "6.55\" FHD+ AMOLED 120Hz", "os": "Android 13 (MIUI 14)", "5g": true}',
 'mid-range'),

-- Premium Mobiles (55k-1L)
('mobile', 'Samsung Galaxy S23', 'Samsung', 74999, 4.6,
 'Flagship Snapdragon 8 Gen 2, expert-grade 50MP camera with 100x Space Zoom, and Gorilla Glass Victus 2. Pure power.',
 'https://images.pexels.com/photos/699122/pexels-photo-699122.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Snapdragon 8 Gen 2", "ram": "8GB", "storage": "128GB", "camera": "50MP OIS + 12MP + 10MP 3x", "battery": "3900mAh", "display": "6.1\" FHD+ Dynamic AMOLED 120Hz", "os": "Android 14 (One UI 6.1)", "5g": true, "waterproof": "IP68"}',
 'premium'),

('mobile', 'Apple iPhone 15', 'Apple', 79900, 4.7,
 'Dynamic Island, USB-C connector, 48MP main camera, A16 Bionic chip, and ceramic shield protection. The benchmark for smartphones.',
 'https://images.pexels.com/photos/1279107/pexels-photo-1279107.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "A16 Bionic", "ram": "6GB", "storage": "128GB", "camera": "48MP OIS + 12MP Ultra Wide", "battery": "3877mAh", "display": "6.1\" Super Retina XDR OLED", "os": "iOS 17", "5g": true, "waterproof": "IP68"}',
 'premium'),

('mobile', 'OnePlus 12', 'OnePlus', 64999, 4.6,
 'Snapdragon 8 Gen 3, Hasselblad-tuned cameras, 100W SUPERVOOC + 50W wireless charging, and a butter-smooth 120Hz display.',
 'https://images.pexels.com/photos/1092644/pexels-photo-1092644.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Snapdragon 8 Gen 3", "ram": "12GB", "storage": "256GB", "camera": "50MP OIS + 64MP Periscope + 48MP Ultra Wide", "battery": "5400mAh", "display": "6.82\" QHD+ LTPO AMOLED 120Hz", "os": "Android 14 (OxygenOS 14)", "5g": true, "waterproof": "IP65"}',
 'premium'),

('mobile', 'Xiaomi 14', 'Xiaomi', 69999, 4.6,
 'Co-engineered with Leica, Snapdragon 8 Gen 3, variable aperture f/1.42-f/4 camera, HyperOS for smarter AI features.',
 'https://images.pexels.com/photos/404280/pexels-photo-404280.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Snapdragon 8 Gen 3", "ram": "12GB", "storage": "256GB", "camera": "50MP Leica OIS + 50MP Telephoto + 50MP Ultra Wide", "battery": "4610mAh", "display": "6.36\" LTPO AMOLED 120Hz", "os": "Android 14 (HyperOS)", "5g": true, "waterproof": "IP68"}',
 'premium'),

-- Flagship Mobiles (1L+)
('mobile', 'Apple iPhone 15 Pro', 'Apple', 134900, 4.8,
 'Titanium design, A17 Pro chip, Action Button, USB 3.0, and a 48MP camera with 5x Tetraprism periscope. The pro choice.',
 'https://images.pexels.com/photos/699122/pexels-photo-699122.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "A17 Pro", "ram": "8GB", "storage": "128GB", "camera": "48MP OIS + 12MP Ultra Wide + 12MP 5x Periscope", "battery": "3274mAh", "display": "6.1\" Super Retina XDR OLED ProMotion 120Hz", "os": "iOS 17", "5g": true, "waterproof": "IP68", "build": "Titanium"}',
 'flagship'),

('mobile', 'Samsung Galaxy S24 Ultra', 'Samsung', 134999, 4.8,
 'Built-in S Pen, 200MP Quad Tele camera, Snapdragon 8 Gen 3, titanium frame, and Galaxy AI features. Redefines ultra.',
 'https://images.pexels.com/photos/1279107/pexels-photo-1279107.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Snapdragon 8 Gen 3", "ram": "12GB", "storage": "256GB", "camera": "200MP OIS + 12MP Ultra Wide + 10MP 3x + 50MP 5x Periscope", "battery": "5000mAh", "display": "6.8\" QHD+ Dynamic AMOLED 120Hz", "os": "Android 14 (One UI 6.1)", "5g": true, "waterproof": "IP68", "s_pen": true}',
 'flagship'),

('mobile', 'Apple iPhone 15 Pro Max', 'Apple', 159900, 4.9,
 'The ultimate iPhone — titanium, A17 Pro, 5x optical zoom periscope, 120Hz ProMotion, and the longest battery life ever in an iPhone.',
 'https://images.pexels.com/photos/1092644/pexels-photo-1092644.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "A17 Pro", "ram": "8GB", "storage": "256GB", "camera": "48MP OIS + 12MP Ultra Wide + 12MP 5x Periscope", "battery": "4422mAh", "display": "6.7\" Super Retina XDR OLED ProMotion 120Hz", "os": "iOS 17", "5g": true, "waterproof": "IP68", "build": "Titanium"}',
 'flagship'),

('mobile', 'Vivo X100 Pro', 'Vivo', 89999, 4.6,
 'ZEISS-certified periscope telephoto, MediaTek Dimensity 9300, 100W FlashCharge + 50W wireless, premium photography powerhouse.',
 'https://images.pexels.com/photos/404280/pexels-photo-404280.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "MediaTek Dimensity 9300", "ram": "16GB", "storage": "256GB", "camera": "50MP OIS + 50MP Ultra Wide + 100MP ZEISS Periscope", "battery": "5400mAh", "display": "6.78\" LTPO AMOLED 120Hz", "os": "Android 14 (OriginOS 4)", "5g": true, "waterproof": "IP68"}',
 'premium'),

-- =============================================
-- SEED: LAPTOPS (₹45,000 - ₹2,00,000)
-- =============================================

-- Budget Laptops (45k-60k)
('laptop', 'Aspire 3 A315', 'Acer', 45999, 4.1,
 'Reliable everyday laptop with Intel i3 11th Gen, Full HD IPS display, and SSD storage. Perfect entry-level choice for students.',
 'https://images.pexels.com/photos/18105/pexels-photo.jpg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Intel Core i3-1115G4 (11th Gen)", "ram": "8GB DDR4", "storage": "256GB SSD", "display": "15.6\" FHD IPS", "graphics": "Intel UHD Graphics", "battery": "7.5 hours", "weight": "1.9kg", "os": "Windows 11 Home"}',
 'budget'),

('laptop', 'Laptop 15s', 'HP', 49999, 4.2,
 'Solid build with AMD Ryzen 5 5500U, fast SSD, and HP''s trusted reliability. Great for students and everyday office tasks.',
 'https://images.pexels.com/photos/1229861/pexels-photo-1229861.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "AMD Ryzen 5 5500U", "ram": "8GB DDR4", "storage": "512GB SSD", "display": "15.6\" FHD IPS Anti-glare", "graphics": "AMD Radeon Graphics", "battery": "8 hours", "weight": "1.75kg", "os": "Windows 11 Home"}',
 'budget'),

('laptop', 'IdeaPad Slim 3', 'Lenovo', 47999, 4.2,
 'Thin, lightweight laptop with AMD Ryzen 5 5600H, ideal for students with a 6-hour battery and solid multi-tasking performance.',
 'https://images.pexels.com/photos/205421/pexels-photo-205421.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "AMD Ryzen 5 5600H", "ram": "8GB DDR4", "storage": "512GB SSD", "display": "15.6\" FHD IPS 60Hz", "graphics": "AMD Radeon Graphics", "battery": "6 hours", "weight": "1.65kg", "os": "Windows 11 Home"}',
 'budget'),

-- Mid-range Laptops (60k-90k)
('laptop', 'Inspiron 15 3530', 'Dell', 65999, 4.3,
 'Balanced performance with Intel i5 12th Gen, 16GB RAM, FHD display with narrow bezels, and excellent build quality from Dell.',
 'https://images.pexels.com/photos/18105/pexels-photo.jpg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Intel Core i5-1235U (12th Gen)", "ram": "16GB DDR4", "storage": "512GB SSD", "display": "15.6\" FHD IPS 120Hz", "graphics": "Intel Iris Xe Graphics", "battery": "9 hours", "weight": "1.72kg", "os": "Windows 11 Home"}',
 'mid-range'),

('laptop', 'VivoBook 15 OLED', 'Asus', 72999, 4.4,
 'Vibrant OLED display, AMD Ryzen 7 5800H, backlit keyboard, and slim profile — creative professionals will love this machine.',
 'https://images.pexels.com/photos/1229861/pexels-photo-1229861.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "AMD Ryzen 7 5800H", "ram": "16GB DDR4", "storage": "512GB SSD", "display": "15.6\" FHD OLED 60Hz", "graphics": "AMD Radeon Vega 8", "battery": "7 hours", "weight": "1.8kg", "os": "Windows 11 Home"}',
 'mid-range'),

('laptop', 'Pavilion 15', 'HP', 74999, 4.4,
 'Intel i5 13th Gen powerhouse for professionals. Fast processor, premium design, dual speakers, and long battery life.',
 'https://images.pexels.com/photos/205421/pexels-photo-205421.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Intel Core i5-1335U (13th Gen)", "ram": "16GB DDR4", "storage": "512GB SSD", "display": "15.6\" FHD IPS 144Hz", "graphics": "Intel Iris Xe Graphics", "battery": "10 hours", "weight": "1.75kg", "os": "Windows 11 Home"}',
 'mid-range'),

('laptop', 'ThinkPad E14 Gen 5', 'Lenovo', 82999, 4.5,
 'Business-grade durability meets Intel i5 13th Gen performance. MIL-SPEC tested, excellent keyboard, and enterprise security built in.',
 'https://images.pexels.com/photos/18105/pexels-photo.jpg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Intel Core i5-1335U (13th Gen)", "ram": "16GB DDR5", "storage": "512GB SSD", "display": "14\" WUXGA IPS Anti-glare", "graphics": "Intel Iris Xe Graphics", "battery": "12 hours", "weight": "1.56kg", "os": "Windows 11 Pro"}',
 'mid-range'),

-- Premium Laptops (90k-1.5L)
('laptop', 'XPS 13 Plus', 'Dell', 119999, 4.6,
 'Ultra-premium ultrabook with Intel Core Ultra 7, edge-to-edge keyboard, 13.4\" OLED display. Dell''s crown jewel.',
 'https://images.pexels.com/photos/1229861/pexels-photo-1229861.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Intel Core Ultra 7 155H (14th Gen)", "ram": "16GB LPDDR5", "storage": "512GB SSD", "display": "13.4\" FHD+ OLED Touch", "graphics": "Intel Arc Graphics", "battery": "11 hours", "weight": "1.26kg", "os": "Windows 11 Home"}',
 'premium'),

('laptop', 'MacBook Air M2', 'Apple', 114900, 4.8,
 'Fanless, all-day battery, Apple M2 chip, Liquid Retina display, and the lightest MacBook ever. The perfect everyday laptop.',
 'https://images.pexels.com/photos/205421/pexels-photo-205421.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Apple M2 (8-core CPU, 8-core GPU)", "ram": "8GB Unified Memory", "storage": "256GB SSD", "display": "13.6\" Liquid Retina 2560x1664", "graphics": "Apple 8-core GPU", "battery": "18 hours", "weight": "1.24kg", "os": "macOS Sonoma"}',
 'premium'),

('laptop', 'Spectre x360 14', 'HP', 134999, 4.6,
 '2-in-1 premium convertible with Intel i7 13th Gen, OLED touch display, built-in stylus, and gem-cut design. Luxury meets productivity.',
 'https://images.pexels.com/photos/18105/pexels-photo.jpg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Intel Core i7-1355U (13th Gen)", "ram": "16GB LPDDR5", "storage": "1TB SSD", "display": "14\" WUXGA+ OLED Touch 2-in-1", "graphics": "Intel Iris Xe Graphics", "battery": "13 hours", "weight": "1.55kg", "os": "Windows 11 Home"}',
 'premium'),

('laptop', 'ROG Zephyrus G14', 'Asus', 139999, 4.7,
 'Compact gaming powerhouse with AMD Ryzen 9 + RTX 4060, AniMe Matrix LED lid, 165Hz QHD display, and MUX Switch for max FPS.',
 'https://images.pexels.com/photos/1229861/pexels-photo-1229861.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "AMD Ryzen 9 7940HS", "ram": "16GB DDR5", "storage": "1TB SSD", "display": "14\" QHD 165Hz IPS", "graphics": "NVIDIA RTX 4060 8GB", "battery": "8 hours", "weight": "1.65kg", "os": "Windows 11 Home"}',
 'premium'),

-- Flagship Laptops (1.5L+)
('laptop', 'MacBook Pro M3 14"', 'Apple', 168900, 4.9,
 'ProMotion 120Hz Liquid Retina XDR, Apple M3 chip, 18 hours battery, Thunderbolt 4, and HDMI. The apex of laptop engineering.',
 'https://images.pexels.com/photos/205421/pexels-photo-205421.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Apple M3 (8-core CPU, 10-core GPU)", "ram": "8GB Unified Memory", "storage": "512GB SSD", "display": "14.2\" Liquid Retina XDR ProMotion 120Hz", "graphics": "Apple 10-core GPU", "battery": "18 hours", "weight": "1.55kg", "os": "macOS Sonoma"}',
 'flagship'),

('laptop', 'XPS 15 9530', 'Dell', 169999, 4.7,
 'Intel i9 13th Gen, RTX 4070, stunning 4K OLED touch display — Dell''s most powerful consumer laptop for creative professionals.',
 'https://images.pexels.com/photos/18105/pexels-photo.jpg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Intel Core i9-13900H (13th Gen)", "ram": "32GB DDR5", "storage": "1TB SSD", "display": "15.6\" 4K OLED Touch", "graphics": "NVIDIA RTX 4070 8GB", "battery": "9 hours", "weight": "1.86kg", "os": "Windows 11 Home"}',
 'flagship'),

-- =============================================
-- SEED: TABLETS (₹60,000 - ₹3,00,000)
-- =============================================

('tablet', 'Galaxy Tab S9 FE', 'Samsung', 64999, 4.4,
 'Fan Edition with IP68 waterproofing, S Pen included, 10.9\" TFT display, and Exynos 1380 — great productivity tablet.',
 'https://images.pexels.com/photos/1334597/pexels-photo-1334597.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Exynos 1380", "ram": "8GB", "storage": "128GB", "display": "10.9\" FHD+ TFT 90Hz", "battery": "8000mAh", "s_pen": true, "waterproof": "IP68", "connectivity": "Wi-Fi 6, Bluetooth 5.3"}',
 'budget'),

('tablet', 'iPad Air M1', 'Apple', 74900, 4.7,
 'Apple M1 chip in a sleek, thin body. Supports Apple Pencil 2 and Magic Keyboard. Center Stage camera for video calls.',
 'https://images.pexels.com/photos/2588757/pexels-photo-2588757.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Apple M1 (8-core)", "ram": "8GB", "storage": "64GB", "display": "10.9\" Liquid Retina 2360x1640", "battery": "28.65Wh", "apple_pencil": "2nd Gen", "magic_keyboard": true, "connectivity": "Wi-Fi 6, Bluetooth 5.0"}',
 'mid-range'),

('tablet', 'Galaxy Tab S9', 'Samsung', 82999, 4.5,
 'Snapdragon 8 Gen 2, Dynamic AMOLED 2X display, IP68 waterproof, S Pen in box, DeX mode for desktop-like productivity.',
 'https://images.pexels.com/photos/1334597/pexels-photo-1334597.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Snapdragon 8 Gen 2", "ram": "8GB", "storage": "128GB", "display": "11\" WQXGA Dynamic AMOLED 2X 120Hz", "battery": "8400mAh", "s_pen": true, "waterproof": "IP68", "connectivity": "Wi-Fi 6E, Bluetooth 5.3"}',
 'mid-range'),

('tablet', 'Galaxy Tab S9+', 'Samsung', 99999, 4.6,
 'Massive 12.4\" Dynamic AMOLED 2X display, Snapdragon 8 Gen 2, S Pen, IP68 — the ultimate Android tablet for media and work.',
 'https://images.pexels.com/photos/2588757/pexels-photo-2588757.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Snapdragon 8 Gen 2", "ram": "12GB", "storage": "256GB", "display": "12.4\" WQXGA+ Dynamic AMOLED 2X 120Hz", "battery": "10090mAh", "s_pen": true, "waterproof": "IP68", "connectivity": "Wi-Fi 6E, Bluetooth 5.3"}',
 'premium'),

('tablet', 'iPad Pro M2 11"', 'Apple', 119900, 4.8,
 'Apple M2 chip with ProMotion 120Hz Liquid Retina, Thunderbolt port, Center Stage, and support for Apple Pencil hover. Pro in every sense.',
 'https://images.pexels.com/photos/1334597/pexels-photo-1334597.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Apple M2 (8-core)", "ram": "8GB", "storage": "128GB", "display": "11\" Liquid Retina ProMotion 120Hz 2388x1668", "battery": "28.65Wh", "apple_pencil": "2nd Gen (Hover)", "thunderbolt": true, "connectivity": "Wi-Fi 6E, Bluetooth 5.3"}',
 'premium'),

('tablet', 'Galaxy Tab S9 Ultra', 'Samsung', 129999, 4.7,
 'Massive 14.6\" Super AMOLED, Snapdragon 8 Gen 2, dual front cameras, 12,000mAh battery — the most powerful Android tablet.',
 'https://images.pexels.com/photos/2588757/pexels-photo-2588757.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Snapdragon 8 Gen 2", "ram": "12GB", "storage": "256GB", "display": "14.6\" WQXGA+ Dynamic AMOLED 2X 120Hz", "battery": "11200mAh", "s_pen": true, "waterproof": "IP68", "connectivity": "Wi-Fi 6E, Bluetooth 5.3"}',
 'flagship'),

('tablet', 'iPad Pro M2 12.9"', 'Apple', 169900, 4.9,
 'Mini LED Liquid Retina XDR, M2 chip with 10-core GPU, Thunderbolt 4, and pro-grade cameras. The most capable iPad ever made.',
 'https://images.pexels.com/photos/1334597/pexels-photo-1334597.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"processor": "Apple M2 (8-core)", "ram": "8GB", "storage": "128GB", "display": "12.9\" Liquid Retina XDR mini-LED ProMotion 120Hz 2732x2048", "battery": "40.88Wh", "apple_pencil": "2nd Gen (Hover)", "thunderbolt": true, "connectivity": "Wi-Fi 6E, Bluetooth 5.3"}',
 'flagship'),

-- =============================================
-- SEED: HEADPHONES (₹2,000 - ₹1,00,000)
-- =============================================

('headphone', 'Rockerz 550', 'boAt', 2499, 4.0,
 'Affordable over-ear headphone with 20-hour battery, built-in mic, foldable design, and boAt Signature Sound. Great starter pick.',
 'https://images.pexels.com/photos/577769/pexels-photo-577769.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"type": "Over-ear Wireless", "battery": "20 hours", "driver": "40mm", "anc": false, "connectivity": "Bluetooth 5.0", "charging": "Micro USB", "weight": "250g"}',
 'budget'),

('headphone', 'Tune 770NC', 'JBL', 9999, 4.3,
 'Active Noise Cancellation, 70-hour mega battery, Pure Bass Sound, and adaptive ANC. JBL''s best value ANC headphone.',
 'https://images.pexels.com/photos/3394650/pexels-photo-3394650.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"type": "Over-ear Wireless", "battery": "70 hours (ANC on: 44h)", "driver": "40mm", "anc": true, "connectivity": "Bluetooth 5.3", "charging": "USB-C", "weight": "223g"}',
 'budget'),

('headphone', 'WH-1000XM4', 'Sony', 24990, 4.7,
 'Industry-leading ANC with Speak-to-Chat, 30-hour battery, multipoint connection, DSEE Extreme upscaling. The gold standard.',
 'https://images.pexels.com/photos/577769/pexels-photo-577769.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"type": "Over-ear Wireless", "battery": "30 hours", "driver": "40mm", "anc": true, "ldac": true, "connectivity": "Bluetooth 5.0 Multipoint", "charging": "USB-C", "weight": "254g"}',
 'mid-range'),

('headphone', 'QuietComfort 45', 'Bose', 29900, 4.7,
 'Bose''s signature comfort with world-class ANC, 24-hour battery, and Aware Mode to let in the outside world. Effortless listening.',
 'https://images.pexels.com/photos/3394650/pexels-photo-3394650.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"type": "Over-ear Wireless", "battery": "24 hours", "driver": "Custom Bose", "anc": true, "connectivity": "Bluetooth 5.1 Multipoint", "charging": "USB-C", "weight": "238g"}',
 'mid-range'),

('headphone', 'WH-1000XM5', 'Sony', 34990, 4.8,
 'Next-gen ANC with 8 microphones, 30-hour battery, Auto NC Optimizer, and premium carbon fiber build. The pinnacle of wireless audio.',
 'https://images.pexels.com/photos/577769/pexels-photo-577769.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"type": "Over-ear Wireless", "battery": "30 hours", "driver": "30mm", "anc": true, "ldac": true, "multipoint": true, "connectivity": "Bluetooth 5.2", "charging": "USB-C", "weight": "250g"}',
 'premium'),

('headphone', 'AirPods Max', 'Apple', 59900, 4.6,
 'Computational audio, Apple H1 chip-powered ANC, Spatial Audio with head tracking, and lush stainless steel build. Pure Apple luxury.',
 'https://images.pexels.com/photos/3394650/pexels-photo-3394650.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"type": "Over-ear Wireless", "battery": "20 hours", "driver": "40mm dynamic", "anc": true, "spatial_audio": true, "connectivity": "Bluetooth 5.0", "charging": "Lightning", "weight": "385g"}',
 'flagship'),

-- =============================================
-- SEED: EARPHONES (₹2,000 - ₹50,000)
-- =============================================

('earphone', 'Airdopes 141', 'boAt', 2099, 4.1,
 'True Wireless earbuds with 42-hour total playback, ENx mic, Bluetooth 5.3, and IPX4 water resistance. Unbeatable value.',
 'https://images.pexels.com/photos/3587478/pexels-photo-3587478.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"type": "True Wireless", "battery": "6h + 36h case", "anc": false, "waterproof": "IPX4", "connectivity": "Bluetooth 5.3", "charging": "USB-C", "driver": "8mm"}',
 'budget'),

('earphone', 'Elite 5', 'Jabra', 12999, 4.4,
 'Hybrid ANC, 6 microphones, IP55 rated, 28 total hours, and Spotify Tap integration. Excellent all-rounder TWS earbuds.',
 'https://images.pexels.com/photos/610945/pexels-photo-610945.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"type": "True Wireless", "battery": "7h + 21h case", "anc": true, "waterproof": "IP55", "connectivity": "Bluetooth 5.2 Multipoint", "charging": "USB-C + Wireless", "driver": "6mm"}',
 'mid-range'),

('earphone', 'Galaxy Buds2 Pro', 'Samsung', 17499, 4.5,
 'Intelligent ANC, Hi-Fi 24-bit audio, 360° Audio, Auto Switch between Galaxy devices, and compact ergonomic design.',
 'https://images.pexels.com/photos/3587478/pexels-photo-3587478.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"type": "True Wireless", "battery": "5h + 18h case", "anc": true, "hi_fi": "24-bit", "connectivity": "Bluetooth 5.3", "charging": "USB-C + Wireless", "driver": "10mm + 6.3mm planar"}',
 'mid-range'),

('earphone', 'AirPods 3rd Gen', 'Apple', 19900, 4.6,
 'Spatial Audio with dynamic head tracking, Adaptive EQ, IPX4, MagSafe charging, and 30 hours total battery. Pure Apple magic.',
 'https://images.pexels.com/photos/610945/pexels-photo-610945.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"type": "True Wireless (Open-fit)", "battery": "6h + 24h case", "anc": false, "spatial_audio": true, "waterproof": "IPX4", "connectivity": "Bluetooth 5.0", "charging": "Lightning + MagSafe"}',
 'mid-range'),

('earphone', 'AirPods Pro 2nd Gen', 'Apple', 24900, 4.8,
 'H2 chip-powered ANC, Adaptive Transparency, Personalized Spatial Audio, USB-C charging, and 2x better noise cancellation than Gen 1.',
 'https://images.pexels.com/photos/3587478/pexels-photo-3587478.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"type": "True Wireless (In-ear)", "battery": "6h + 24h case", "anc": true, "spatial_audio": true, "waterproof": "IP54", "connectivity": "Bluetooth 5.3", "charging": "USB-C + MagSafe", "chip": "Apple H2"}',
 'premium'),

('earphone', 'WF-1000XM5', 'Sony', 24990, 4.8,
 'World''s best ANC in earbuds — 8 microphones, LDAC, DSEE Extreme, Speak-to-Chat, and 36-hour total battery. Audiophile-grade TWS.',
 'https://images.pexels.com/photos/610945/pexels-photo-610945.jpeg?auto=compress&cs=tinysrgb&w=400',
 '{"type": "True Wireless (In-ear)", "battery": "8h + 24h case", "anc": true, "ldac": true, "waterproof": "IPX4", "connectivity": "Bluetooth 5.3 Multipoint", "charging": "USB-C + Wireless", "driver": "8.4mm"}',
 'premium');

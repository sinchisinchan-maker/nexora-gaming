-- NEXORA GAMING: seed.sql
-- Comprehensive Indian Rupee (INR) catalogue seed data across all gaming categories

INSERT INTO public.categories (id, name, slug, description, image_url, is_active) VALUES
  ('11111111-1111-4111-8111-000000000001', 'Gaming Laptops', 'gaming-laptops', 'High-refresh RTX & Ryzen powered esports laptops', 'https://images.unsplash.com/photo-1603302576837-37561b2e2302?w=800', TRUE),
  ('11111111-1111-4111-8111-000000000002', 'Gaming Desktops', 'gaming-desktops', 'Custom liquid-cooled & air-cooled gaming rigs', 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?w=800', TRUE),
  ('11111111-1111-4111-8111-000000000003', 'Gaming Monitors', 'gaming-monitors', 'OLED, IPS 240Hz-360Hz ultra-low latency displays', 'https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?w=800', TRUE),
  ('11111111-1111-4111-8111-000000000004', 'Gaming Keyboards', 'gaming-keyboards', 'Hot-swappable mechanical & Hall-effect rapid trigger keyboards', 'https://images.unsplash.com/photo-1595225476474-87563907a212?w=800', TRUE),
  ('11111111-1111-4111-8111-000000000005', 'Gaming Mice', 'gaming-mice', 'Ultra-lightweight 8KHz wireless esports mice', 'https://images.unsplash.com/photo-1527814050087-3793815479db?w=800', TRUE),
  ('11111111-1111-4111-8111-000000000006', 'Gaming Headsets', 'gaming-headsets', 'Spatial 7.1 surround wireless & studio gaming headsets', 'https://images.unsplash.com/photo-1618366712010-f4ae9c647dcb?w=800', TRUE),
  ('11111111-1111-4111-8111-000000000007', 'Gaming Controllers', 'gaming-controllers', 'Pro Hall-effect trigger & back-paddle controllers', 'https://images.unsplash.com/photo-1592840496694-26d035b52b48?w=800', TRUE),
  ('11111111-1111-4111-8111-000000000008', 'Gaming Chairs', 'gaming-chairs', 'Ergonomic lumbar support & breathable pro seating', 'https://images.unsplash.com/photo-1598550476439-6847785fcea6?w=800', TRUE),
  ('11111111-1111-4111-8111-000000000009', 'Gaming Accessories', 'gaming-accessories', 'RGB desks, XXL speed mousepads, capture cards & mics', 'https://images.unsplash.com/photo-1616588589676-62b3bd4ff6d2?w=800', TRUE)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.brands (id, name, logo_url, description) VALUES
  ('22222222-2222-4222-8222-000000000001', 'ASUS ROG', 'https://images.unsplash.com/photo-1614680376573-df3480f0c6ff?w=200', 'Republic of Gamers flagship hardware'),
  ('22222222-2222-4222-8222-000000000002', 'Razer', 'https://images.unsplash.com/photo-1614680376573-df3480f0c6ff?w=200', 'For Gamers. By Gamers.'),
  ('22222222-2222-4222-8222-000000000003', 'Logitech G', 'https://images.unsplash.com/photo-1614680376573-df3480f0c6ff?w=200', 'LIGHTSPEED & HERO esports peripherals'),
  ('22222222-2222-4222-8222-000000000004', 'MSI', 'https://images.unsplash.com/photo-1614680376573-df3480f0c6ff?w=200', 'True Gaming laptops, rigs & QD-OLED monitors'),
  ('22222222-2222-4222-8222-000000000005', 'HyperX', 'https://images.unsplash.com/photo-1614680376573-df3480f0c6ff?w=200', 'Pro tournament audio & keyboards'),
  ('22222222-2222-4222-8222-000000000006', 'Secretlab', 'https://images.unsplash.com/photo-1614680376573-df3480f0c6ff?w=200', 'Championship ergonomic gaming chairs & desks'),
  ('22222222-2222-4222-8222-000000000007', 'SteelSeries', 'https://images.unsplash.com/photo-1614680376573-df3480f0c6ff?w=200', 'Precision esports peripherals & headsets'),
  ('22222222-2222-4222-8222-000000000008', 'Nexora Forge', 'https://images.unsplash.com/photo-1614680376573-df3480f0c6ff?w=200', 'Custom-engineered Nexora Indian gaming hardware')
ON CONFLICT (name) DO NOTHING;

-- 18 Rich Products (2 per category)
INSERT INTO public.products (id, category_id, brand_id, name, slug, description, price, original_price, sku, stock_quantity, rating, warranty, is_featured, is_active) VALUES
  ('33333333-3333-4333-8333-000000000001', '11111111-1111-4111-8111-000000000001', '22222222-2222-4222-8222-000000000001', 'ASUS ROG Strix G16 RTX 4070', 'asus-rog-strix-g16-rtx4070', '16-inch QHD+ 240Hz Nebula Display powered by Intel Core i9-14900HX and NVIDIA GeForce RTX 4070 8GB.', 159990.00, 179990.00, 'NXG-LAP-001', 14, 4.85, '2 Years Onsite Warranty', TRUE, TRUE),
  ('33333333-3333-4333-8333-000000000002', '11111111-1111-4111-8111-000000000001', '22222222-2222-4222-8222-000000000004', 'MSI Katana 15 RTX 4060', 'msi-katana-15-rtx4060', '15.6-inch FHD 144Hz IPS gaming laptop with Intel Core i7-13620H, 16GB DDR5, 1TB NVMe SSD and RTX 4060.', 94990.00, 114990.00, 'NXG-LAP-002', 22, 4.60, '2 Years Carry-in Warranty', FALSE, TRUE),

  ('33333333-3333-4333-8333-000000000003', '11111111-1111-4111-8111-000000000002', '22222222-2222-4222-8222-000000000008', 'Nexora Forge Titan RTX 4080 Super Rig', 'nexora-forge-titan-4080s', '360mm AIO liquid-cooled desktop with Ryzen 7 9800X3D, RTX 4080 Super 16GB, 32GB DDR5-6000 & 2TB Gen4 SSD.', 234990.00, 259990.00, 'NXG-DSK-001', 6, 4.95, '3 Years Nexora Care Warranty', TRUE, TRUE),
  ('33333333-3333-4333-8333-000000000004', '11111111-1111-4111-8111-000000000002', '22222222-2222-4222-8222-000000000008', 'Nexora Forge Pulse RTX 4060 Ti Rig', 'nexora-forge-pulse-4060ti', '1080p/1440p competitive esports desktop with Ryzen 5 7600X, RTX 4060 Ti, 16GB DDR5 & tempered glass ARGB chassis.', 109990.00, 124990.00, 'NXG-DSK-002', 11, 4.72, '3 Years Nexora Care Warranty', FALSE, TRUE),

  ('33333333-3333-4333-8333-000000000005', '11111111-1111-4111-8111-000000000003', '22222222-2222-4222-8222-000000000004', 'MSI MPG 271QRX QD-OLED 360Hz', 'msi-mpg-271qrx-oled-360hz', '27-inch WQHD QD-OLED gaming monitor with 0.03ms GtG response time, 360Hz refresh rate & USB-C 90W PD.', 82990.00, 94990.00, 'NXG-MON-001', 9, 4.90, '3 Years Burn-In Warranty', TRUE, TRUE),
  ('33333333-3333-4333-8333-000000000006', '11111111-1111-4111-8111-000000000003', '22222222-2222-4222-8222-000000000001', 'ASUS ROG Strix XG27ACS 180Hz', 'asus-rog-xg27acs-180hz', '27-inch 1440p Fast IPS monitor with 1ms GtG, ELMB Sync, G-SYNC compatible and ergonomic tripod socket.', 24990.00, 29990.00, 'NXG-MON-002', 30, 4.68, '3 Years Onsite Warranty', FALSE, TRUE),

  ('33333333-3333-4333-8333-000000000007', '11111111-1111-4111-8111-000000000004', '22222222-2222-4222-8222-000000000002', 'Razer Huntsman V3 Pro TKL', 'razer-huntsman-v3-pro-tkl', 'Analog optical Gen-2 switches with Rapid Trigger Mode, adjustable actuation 0.1-4.0mm and magnetic wrist rest.', 19990.00, 22990.00, 'NXG-KEY-001', 18, 4.88, '2 Years Razer India Warranty', TRUE, TRUE),
  ('33333333-3333-4333-8333-000000000008', '11111111-1111-4111-8111-000000000004', '22222222-2222-4222-8222-000000000005', 'HyperX Alloy Origins Core', 'hyperx-alloy-origins-core', 'Compact TKL aircraft-grade aluminum mechanical keyboard with per-key RGB and detachable USB-C cable.', 6990.00, 8990.00, 'NXG-KEY-002', 40, 4.65, '2 Years Manufacturer Warranty', FALSE, TRUE),

  ('33333333-3333-4333-8333-000000000009', '11111111-1111-4111-8111-000000000005', '22222222-2222-4222-8222-000000000003', 'Logitech G PRO X Superlight 2', 'logitech-g-pro-x-superlight-2', '60g ultra-lightweight wireless esports mouse with HERO 2 44K DPI sensor and LIGHTFORCE hybrid switches.', 13495.00, 15995.00, 'NXG-MOU-001', 27, 4.92, '2 Years Logitech Warranty', TRUE, TRUE),
  ('33333333-3333-4333-8333-000000000010', '11111111-1111-4111-8111-000000000005', '22222222-2222-4222-8222-000000000002', 'Razer DeathAdder Essential', 'razer-deathadder-essential', 'Ergonomic 6400 DPI optical sensor gaming mouse built for long competitive FPS and MOBA sessions.', 1499.00, 2499.00, 'NXG-MOU-002', 75, 4.55, '2 Years Razer India Warranty', FALSE, TRUE),

  ('33333333-3333-4333-8333-000000000011', '11111111-1111-4111-8111-000000000006', '22222222-2222-4222-8222-000000000007', 'SteelSeries Arctis Nova Pro Wireless', 'steelseries-arctis-nova-pro-wireless', 'Active Noise Cancellation, dual-battery hot-swap system, 360° Spatial Audio & multi-system OLED base station.', 29990.00, 34990.00, 'NXG-HDS-001', 12, 4.91, '1 Year SteelSeries Warranty', TRUE, TRUE),
  ('33333333-3333-4333-8333-000000000012', '11111111-1111-4111-8111-000000000006', '22222222-2222-4222-8222-000000000005', 'HyperX Cloud III Wireless', 'hyperx-cloud-iii-wireless', '120-hour battery life, angled 53mm drivers, DTS Headphone:X spatial audio and ultra-clear detachable mic.', 11990.00, 14990.00, 'NXG-HDS-002', 35, 4.74, '2 Years HyperX Warranty', FALSE, TRUE),

  ('33333333-3333-4333-8333-000000000013', '11111111-1111-4111-8111-000000000007', '22222222-2222-4222-8222-000000000002', 'Razer Wolverine V3 Pro', 'razer-wolverine-v3-pro', 'Wireless esports controller with 4 mouse-click back paddles, Hall-effect thumbsticks and Chroma RGB.', 17990.00, 19990.00, 'NXG-CTR-001', 16, 4.82, '1 Year Razer Warranty', TRUE, TRUE),
  ('33333333-3333-4333-8333-000000000014', '11111111-1111-4111-8111-000000000007', '22222222-2222-4222-8222-000000000008', 'Nexora Apex Hall-Effect Controller', 'nexora-apex-controller', 'Zero-drift Hall-effect triggers and sticks, 1000Hz wired polling, tri-mode PC/Android/Console support.', 3990.00, 4990.00, 'NXG-CTR-002', 50, 4.66, '1 Year Nexora Warranty', FALSE, TRUE),

  ('33333333-3333-4333-8333-000000000015', '11111111-1111-4111-8111-000000000008', '22222222-2222-4222-8222-000000000006', 'Secretlab TITAN Evo SoftWeave', 'secretlab-titan-evo', '4-way L-ADAPT lumbar support, magnetic memory foam head pillow, 4D full-metal armrests & 165° recline.', 46990.00, 52990.00, 'NXG-CHR-001', 10, 4.94, '5 Years Extended Warranty', TRUE, TRUE),
  ('33333333-3333-4333-8333-000000000016', '11111111-1111-4111-8111-000000000008', '22222222-2222-4222-8222-000000000008', 'Nexora Stealth Pro Ergonomic Chair', 'nexora-stealth-pro-chair', 'Breathable mesh + cold-cure foam ergonomic gaming chair engineered for 10+ hour marathon comfort.', 16990.00, 21990.00, 'NXG-CHR-002', 20, 4.58, '3 Years Nexora Warranty', FALSE, TRUE),

  ('33333333-3333-4333-8333-000000000017', '11111111-1111-4111-8111-000000000009', '22222222-2222-4222-8222-000000000006', 'Secretlab MAGNUS Pro Metal Desk', 'secretlab-magnus-pro-desk', 'Motorized sit-to-stand magnetic gaming desk with single-cable power column and full-coverage cable tray.', 64990.00, 72990.00, 'NXG-ACC-001', 8, 4.89, '5 Years Structural Warranty', TRUE, TRUE),
  ('33333333-3333-4333-8333-000000000018', '11111111-1111-4111-8111-000000000009', '22222222-2222-4222-8222-000000000003', 'Logitech G840 XL Cloth Gaming Pad', 'logitech-g840-xl-mousepad', '900x400mm performance-tuned surface texture with stable rubber base for low-DPI flick shots.', 2495.00, 3295.00, 'NXG-ACC-002', 65, 4.71, '1 Year Warranty', FALSE, TRUE)
ON CONFLICT (slug) DO NOTHING;

-- Product Images (2+ per flagship product)
INSERT INTO public.product_images (product_id, image_url, display_order) VALUES
  ('33333333-3333-4333-8333-000000000001', 'https://images.unsplash.com/photo-1603302576837-37561b2e2302?w=900', 0),
  ('33333333-3333-4333-8333-000000000001', 'https://images.unsplash.com/photo-1593642632559-0c6d3fc62b89?w=900', 1),
  ('33333333-3333-4333-8333-000000000002', 'https://images.unsplash.com/photo-1525547719571-a2d4ac8945e2?w=900', 0),
  ('33333333-3333-4333-8333-000000000003', 'https://images.unsplash.com/photo-1587202372775-e229f172b9d7?w=900', 0),
  ('33333333-3333-4333-8333-000000000003', 'https://images.unsplash.com/photo-1591488320449-011701bb6704?w=900', 1),
  ('33333333-3333-4333-8333-000000000004', 'https://images.unsplash.com/photo-1547082299-de196ea013d6?w=900', 0),
  ('33333333-3333-4333-8333-000000000005', 'https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?w=900', 0),
  ('33333333-3333-4333-8333-000000000006', 'https://images.unsplash.com/photo-1586210579191-33b45e38fa2c?w=900', 0),
  ('33333333-3333-4333-8333-000000000007', 'https://images.unsplash.com/photo-1595225476474-87563907a212?w=900', 0),
  ('33333333-3333-4333-8333-000000000008', 'https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=900', 0),
  ('33333333-3333-4333-8333-000000000009', 'https://images.unsplash.com/photo-1527814050087-3793815479db?w=900', 0),
  ('33333333-3333-4333-8333-000000000010', 'https://images.unsplash.com/photo-1615663245857-ac93bb7c39e7?w=900', 0),
  ('33333333-3333-4333-8333-000000000011', 'https://images.unsplash.com/photo-1618366712010-f4ae9c647dcb?w=900', 0),
  ('33333333-3333-4333-8333-000000000012', 'https://images.unsplash.com/photo-1599669454699-248893623440?w=900', 0),
  ('33333333-3333-4333-8333-000000000013', 'https://images.unsplash.com/photo-1592840496694-26d035b52b48?w=900', 0),
  ('33333333-3333-4333-8333-000000000014', 'https://images.unsplash.com/photo-1600080972464-8e5f35f63d08?w=900', 0),
  ('33333333-3333-4333-8333-000000000015', 'https://images.unsplash.com/photo-1598550476439-6847785fcea6?w=900', 0),
  ('33333333-3333-4333-8333-000000000016', 'https://images.unsplash.com/photo-1580480055273-228ff5388ef8?w=900', 0),
  ('33333333-3333-4333-8333-000000000017', 'https://images.unsplash.com/photo-1616588589676-62b3bd4ff6d2?w=900', 0),
  ('33333333-3333-4333-8333-000000000018', 'https://images.unsplash.com/photo-1616763355548-1b606f439f86?w=900', 0);

-- Variants
INSERT INTO public.product_variants (product_id, variant_name, variant_value, additional_price, stock_quantity) VALUES
  ('33333333-3333-4333-8333-000000000001', 'RAM / Storage', '16GB / 1TB SSD', 0.00, 8),
  ('33333333-3333-4333-8333-000000000001', 'RAM / Storage', '32GB / 2TB SSD', 18000.00, 6),
  ('33333333-3333-4333-8333-000000000007', 'Switch Type', 'Analog Optical Gen-2', 0.00, 18),
  ('33333333-3333-4333-8333-000000000008', 'Switch Type', 'HyperX Red Linear', 0.00, 22),
  ('33333333-3333-4333-8333-000000000008', 'Switch Type', 'HyperX Aqua Tactile', 500.00, 18),
  ('33333333-3333-4333-8333-000000000009', 'Color', 'Obsidian Black', 0.00, 15),
  ('33333333-3333-4333-8333-000000000009', 'Color', 'Arctic White', 0.00, 12),
  ('33333333-3333-4333-8333-000000000015', 'Size', 'Regular', 0.00, 6),
  ('33333333-3333-4333-8333-000000000015', 'Size', 'XL', 3000.00, 4)
ON CONFLICT DO NOTHING;

-- Specifications (structured for Comparison Arena)
INSERT INTO public.product_specifications (product_id, specification_name, specification_value) VALUES
  ('33333333-3333-4333-8333-000000000001', 'Processor', 'Intel Core i9-14900HX'),
  ('33333333-3333-4333-8333-000000000001', 'GPU', 'NVIDIA GeForce RTX 4070 8GB (140W)'),
  ('33333333-3333-4333-8333-000000000001', 'Display', '16" QHD+ 240Hz 3ms IPS'),
  ('33333333-3333-4333-8333-000000000001', 'Weight', '2.5 kg'),
  ('33333333-3333-4333-8333-000000000002', 'Processor', 'Intel Core i7-13620H'),
  ('33333333-3333-4333-8333-000000000002', 'GPU', 'NVIDIA GeForce RTX 4060 8GB (105W)'),
  ('33333333-3333-4333-8333-000000000002', 'Display', '15.6" FHD 144Hz IPS'),
  ('33333333-3333-4333-8333-000000000002', 'Weight', '2.25 kg'),
  ('33333333-3333-4333-8333-000000000005', 'Panel', '26.5" QD-OLED 2560x1440'),
  ('33333333-3333-4333-8333-000000000005', 'Refresh Rate', '360Hz'),
  ('33333333-3333-4333-8333-000000000005', 'Response Time', '0.03ms GtG'),
  ('33333333-3333-4333-8333-000000000006', 'Panel', '27" Fast IPS 2560x1440'),
  ('33333333-3333-4333-8333-000000000006', 'Refresh Rate', '180Hz'),
  ('33333333-3333-4333-8333-000000000006', 'Response Time', '1ms GtG'),
  ('33333333-3333-4333-8333-000000000009', 'Sensor', 'HERO 2 (44,000 DPI)'),
  ('33333333-3333-4333-8333-000000000009', 'Weight', '60g'),
  ('33333333-3333-4333-8333-000000000009', 'Polling Rate', '4000Hz Wireless'),
  ('33333333-3333-4333-8333-000000000010', 'Sensor', '6,400 DPI Optical'),
  ('33333333-3333-4333-8333-000000000010', 'Weight', '96g'),
  ('33333333-3333-4333-8333-000000000010', 'Polling Rate', '1000Hz Wired')
ON CONFLICT DO NOTHING;

-- Coupons
INSERT INTO public.coupons (code, discount_type, discount_value, minimum_order_amount, maximum_discount, usage_limit, expiry_date, is_active) VALUES
  ('NEXORA10', 'percentage', 10.00, 2500.00, 5000.00, 1000, NOW() + INTERVAL '180 days', TRUE),
  ('LEVELUP500', 'fixed', 500.00, 2999.00, 500.00, 500, NOW() + INTERVAL '180 days', TRUE),
  ('PROBUILDER15', 'percentage', 15.00, 50000.00, 15000.00, 250, NOW() + INTERVAL '90 days', TRUE)
ON CONFLICT (code) DO NOTHING;

-- Active Flash Sales
INSERT INTO public.flash_sales (title, start_time, end_time, discount_percentage, is_active) VALUES
  ('Weekend Esports Drop — Up to 25% Off Peripherals', NOW() - INTERVAL '1 hour', NOW() + INTERVAL '48 hours', 20.00, TRUE),
  ('OLED & 240Hz Arena Flash Deal', NOW() - INTERVAL '1 hour', NOW() + INTERVAL '24 hours', 15.00, TRUE);

-- Product Bundles
INSERT INTO public.product_bundles (id, title, description, discount, is_active) VALUES
  ('44444444-4444-4444-8444-000000000001', 'Pro FPS Tournament Kit', 'Superlight 2 + Huntsman V3 Pro TKL + G840 XL Pad', 3500.00, TRUE),
  ('44444444-4444-4444-8444-000000000002', 'Streamer Starter Pack', 'Nexora Pulse RTX 4060 Ti Rig + XG27ACS 180Hz + Cloud III Wireless', 7500.00, TRUE)
ON CONFLICT DO NOTHING;

INSERT INTO public.bundle_items (bundle_id, product_id, quantity) VALUES
  ('44444444-4444-4444-8444-000000000001', '33333333-3333-4333-8333-000000000009', 1),
  ('44444444-4444-4444-8444-000000000001', '33333333-3333-4333-8333-000000000007', 1),
  ('44444444-4444-4444-8444-000000000001', '33333333-3333-4333-8333-000000000018', 1),
  ('44444444-4444-4444-8444-000000000002', '33333333-3333-4333-8333-000000000004', 1),
  ('44444444-4444-4444-8444-000000000002', '33333333-3333-4333-8333-000000000006', 1),
  ('44444444-4444-4444-8444-000000000002', '33333333-3333-4333-8333-000000000012', 1)
ON CONFLICT DO NOTHING;

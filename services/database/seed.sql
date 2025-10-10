INSERT INTO products (image_url, thumbnail_url, title, description, brand, category, condition, size, color, our_price, pricing_guidance, status)
VALUES 
    ('https://example.com/image1.jpg', 'https://example.com/thumbnail1.jpg', 'Product 1', 'Description 1', 'Brand 1', 'Category 1', 'new', 'Size 1', 'Color 1', 10.99, '{"suggested_price": 12.99, "confidence": 0.8}', 'uploaded'),
    ('https://example.com/image2.jpg', 'https://example.com/thumbnail2.jpg', 'Product 2', 'Description 2', 'Brand 2', 'Category 2', 'like_new', 'Size 2', 'Color 2', 9.99, '{"suggested_price": 11.99, "confidence": 0.7}', 'uploaded'),
    ('https://example.com/image3.jpg', 'https://example.com/thumbnail3.jpg', 'Product 3', 'Description 3', 'Brand 3', 'Category 3', 'good', 'Size 3', 'Color 3', 8.99, '{"suggested_price": 10.99, "confidence": 0.6}', 'uploaded');

INSERT INTO categories (name_km,name_en) VALUES ('បន្លែ','Vegetables') ON CONFLICT (name_en) DO NOTHING;
INSERT INTO units (code,name_km) VALUES ('kg','គីឡូក្រាម') ON CONFLICT (code) DO NOTHING;

ALTER TABLE product_images ADD COLUMN created_at TIMESTAMPTZ NOT NULL DEFAULT now();
ALTER TABLE product_images ADD COLUMN primary_image BOOLEAN NOT NULL DEFAULT FALSE;
CREATE UNIQUE INDEX uq_product_primary_image ON product_images(product_id) WHERE primary_image = TRUE;

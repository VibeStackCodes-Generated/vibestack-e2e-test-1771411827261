CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TABLE IF NOT EXISTS "reading_lists" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "user_id" UUID NOT NULL,
  "name" TEXT NOT NULL,
  "description" TEXT,
  "sort_order" INTEGER NOT NULL DEFAULT 0,
  "is_system" BOOLEAN NOT NULL DEFAULT false,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_reading_lists_updated_at BEFORE UPDATE ON "reading_lists" FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS "books" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "user_id" UUID NOT NULL,
  "title" TEXT NOT NULL,
  "author" TEXT NOT NULL,
  "genre" TEXT,
  "rating" INTEGER,
  "started_at" TIMESTAMPTZ,
  "finished_at" TIMESTAMPTZ,
  "review" TEXT,
  "notes" TEXT,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_books_updated_at BEFORE UPDATE ON "books" FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS "book_list_items" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "user_id" UUID NOT NULL,
  "book_id" UUID NOT NULL,
  "reading_list_id" UUID NOT NULL,
  "added_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "position" INTEGER NOT NULL DEFAULT 0,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TRIGGER trg_book_list_items_updated_at BEFORE UPDATE ON "book_list_items" FOR EACH ROW EXECUTE FUNCTION update_updated_at();



-- Stats function for books

CREATE OR REPLACE FUNCTION get_books_stats()
RETURNS TABLE(total_count bigint, avg_rating numeric)
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT
    count(*)::bigint,
    avg(rating)::numeric
  FROM public.books;
$$;
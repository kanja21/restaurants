defmodule Restaurants.Repo.Migrations.AddUsernameToUsersAndAdminUsers do
  use Ecto.Migration

  def up do
    alter table(:users) do
      add :username, :string
    end

    alter table(:admin_users) do
      add :username, :string
    end

    flush()

    execute("""
    WITH cleaned AS (
      SELECT
        id,
        COALESCE(
          NULLIF(
            left(
              regexp_replace(
                regexp_replace(lower(split_part(email, '@', 1)), '[^a-z0-9._-]', '', 'g'),
                '^[^a-z0-9]+',
                ''
              ),
              24
            ),
            ''
          ),
          'user'
        ) AS base_u
      FROM users
    ),
    ranked AS (
      SELECT
        id,
        base_u,
        ROW_NUMBER() OVER (PARTITION BY base_u ORDER BY id) AS rn
      FROM cleaned
    )
    UPDATE users u
    SET username = CASE
      WHEN length(r.base_u) < 3 THEN r.base_u || '_' || u.id::text
      WHEN r.rn = 1 THEN r.base_u
      ELSE r.base_u || '_' || u.id::text
    END
    FROM ranked r
    WHERE u.id = r.id AND u.username IS NULL
    """)

    execute("""
    WITH cleaned AS (
      SELECT
        id,
        COALESCE(
          NULLIF(
            left(
              regexp_replace(
                regexp_replace(lower(split_part(email, '@', 1)), '[^a-z0-9._-]', '', 'g'),
                '^[^a-z0-9]+',
                ''
              ),
              24
            ),
            ''
          ),
          'admin'
        ) AS base_u
      FROM admin_users
    ),
    ranked AS (
      SELECT
        id,
        base_u,
        ROW_NUMBER() OVER (PARTITION BY base_u ORDER BY id) AS rn
      FROM cleaned
    )
    UPDATE admin_users a
    SET username = CASE
      WHEN length(r.base_u) < 3 THEN r.base_u || '_' || a.id::text
      WHEN r.rn = 1 THEN r.base_u
      ELSE r.base_u || '_' || a.id::text
    END
    FROM ranked r
    WHERE a.id = r.id AND a.username IS NULL
    """)

    alter table(:users) do
      modify :username, :string, null: false
    end

    alter table(:admin_users) do
      modify :username, :string, null: false
    end

    create unique_index(:users, [:username])
    create unique_index(:admin_users, [:username])
  end

  def down do
    drop unique_index(:admin_users, [:username])
    drop unique_index(:users, [:username])

    alter table(:admin_users) do
      remove :username
    end

    alter table(:users) do
      remove :username
    end
  end
end

"""Initial RigCraft 3D PostgreSQL + TimescaleDB schema

Revision ID: 20261130_0001
Revises:
Create Date: 2026-11-30 21:17:00

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql

revision: str = "20261130_0001"
down_revision: Union[str, None] = None
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    part_category_enum = postgresql.ENUM(
        "CPU",
        "Motherboard",
        "Cooler",
        "RAM",
        "GPU",
        "Storage",
        "PSU",
        "Case",
        "Fan",
        "Monitor",
        "Keyboard",
        "Mouse",
        "Headphones",
        "Speakers",
        "Webcam",
        "UPS",
        "OS",
        "Mousepad",
        "Microphone",
        "Monitor Arm",
        name="part_category_enum",
    )
    user_role_enum = postgresql.ENUM(
        "GUEST", "BUILDER", "CREATOR", "VENDOR", "ADMIN", name="user_role_enum"
    )
    build_mode_enum = postgresql.ENUM("AI", "MANUAL", name="build_mode_enum")
    compatibility_status_enum = postgresql.ENUM(
        "VALID", "WARNING", "ERROR", name="compatibility_status_enum"
    )

    op.create_table(
        "parts",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column("category", part_category_enum, nullable=False),
        sa.Column("brand", sa.String(length=80), nullable=False),
        sa.Column("model_name", sa.String(length=160), nullable=False),
        sa.Column("release_year", sa.Integer(), nullable=False),
        sa.Column("msrp", sa.Numeric(precision=10, scale=2), nullable=False),
        sa.Column(
            "dimensions_mm",
            postgresql.JSONB(astext_type=sa.Text()),
            nullable=False,
        ),
        sa.Column("weight_g", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("tdp_watts", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("color", sa.String(length=40), nullable=False, server_default="Black"),
        sa.Column("model_3d_url", sa.String(length=500), nullable=True),
        sa.Column("is_hero_3d", sa.Boolean(), nullable=False, server_default="false"),
        sa.Column("image_url", sa.String(length=500), nullable=True),
        sa.Column("specs", postgresql.JSONB(astext_type=sa.Text()), nullable=False),
    )
    op.create_index("ix_parts_category", "parts", ["category"])
    op.create_index("ix_parts_brand", "parts", ["brand"])
    op.create_index("ix_parts_category_brand", "parts", ["category", "brand"])
    op.create_index("ix_parts_specs_gin", "parts", ["specs"], postgresql_using="gin")

    op.create_table(
        "retailer_prices",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column(
            "part_id",
            postgresql.UUID(as_uuid=True),
            sa.ForeignKey("parts.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("retailer_name", sa.String(length=100), nullable=False),
        sa.Column("region", sa.String(length=16), nullable=False, server_default="US"),
        sa.Column("currency", sa.String(length=8), nullable=False, server_default="USD"),
        sa.Column("price", sa.Numeric(precision=10, scale=2), nullable=False),
        sa.Column("in_stock", sa.Boolean(), nullable=False, server_default="true"),
        sa.Column("affiliate_url", sa.String(length=500), nullable=True),
        sa.Column("last_updated", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index(
        "ix_retailer_prices_part_region", "retailer_prices", ["part_id", "region"]
    )

    op.create_table(
        "price_history",
        sa.Column("id", postgresql.UUID(as_uuid=True), nullable=False),
        sa.Column("recorded_at", sa.DateTime(timezone=True), nullable=False),
        sa.Column(
            "part_id",
            postgresql.UUID(as_uuid=True),
            sa.ForeignKey("parts.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("price", sa.Numeric(precision=10, scale=2), nullable=False),
        sa.PrimaryKeyConstraint("id", "recorded_at"),
    )
    op.create_index(
        "ix_price_history_part_recorded",
        "price_history",
        ["part_id", "recorded_at"],
    )
    op.execute(
        "SELECT create_hypertable('price_history', 'recorded_at', if_not_exists => TRUE);"
    )

    op.create_table(
        "users",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column("email", sa.String(length=255), nullable=False, unique=True),
        sa.Column("username", sa.String(length=64), nullable=False, unique=True),
        sa.Column("role", user_role_enum, nullable=False, server_default="BUILDER"),
        sa.Column(
            "region_preference", sa.String(length=16), nullable=False, server_default="US"
        ),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index("ix_users_email", "users", ["email"], unique=True)
    op.create_index("ix_users_username", "users", ["username"], unique=True)

    op.create_table(
        "builds",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column(
            "user_id",
            postgresql.UUID(as_uuid=True),
            sa.ForeignKey("users.id", ondelete="SET NULL"),
            nullable=True,
        ),
        sa.Column("title", sa.String(length=160), nullable=False),
        sa.Column("mode", build_mode_enum, nullable=False, server_default="MANUAL"),
        sa.Column(
            "selected_parts", postgresql.JSONB(astext_type=sa.Text()), nullable=False
        ),
        sa.Column(
            "selected_accessories",
            postgresql.JSONB(astext_type=sa.Text()),
            nullable=False,
        ),
        sa.Column(
            "rgb_theme_config", postgresql.JSONB(astext_type=sa.Text()), nullable=False
        ),
        sa.Column(
            "desk_layout", postgresql.JSONB(astext_type=sa.Text()), nullable=False
        ),
        sa.Column(
            "total_price",
            sa.Numeric(precision=12, scale=2),
            nullable=False,
            server_default="0.00",
        ),
        sa.Column(
            "estimated_wattage", sa.Integer(), nullable=False, server_default="0"
        ),
        sa.Column(
            "compatibility_status",
            compatibility_status_enum,
            nullable=False,
            server_default="VALID",
        ),
        sa.Column("is_public", sa.Boolean(), nullable=False, server_default="false"),
        sa.Column("likes_count", sa.Integer(), nullable=False, server_default="0"),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
    )

    op.create_table(
        "ai_sessions",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column(
            "user_id",
            postgresql.UUID(as_uuid=True),
            sa.ForeignKey("users.id", ondelete="SET NULL"),
            nullable=True,
        ),
        sa.Column(
            "answers_json", postgresql.JSONB(astext_type=sa.Text()), nullable=False
        ),
        sa.Column(
            "generated_build_ids",
            postgresql.JSONB(astext_type=sa.Text()),
            nullable=False,
        ),
        sa.Column(
            "ai_explanations", postgresql.JSONB(astext_type=sa.Text()), nullable=False
        ),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False),
    )

    op.create_table(
        "compatibility_rules",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True),
        sa.Column("rule_code", sa.String(length=64), nullable=False, unique=True),
        sa.Column("description", sa.Text(), nullable=False),
        sa.Column("severity", sa.String(length=16), nullable=False, server_default="ERROR"),
        sa.Column(
            "rule_definition", postgresql.JSONB(astext_type=sa.Text()), nullable=False
        ),
        sa.Column("is_active", sa.Boolean(), nullable=False, server_default="true"),
    )


def downgrade() -> None:
    op.drop_table("compatibility_rules")
    op.drop_table("ai_sessions")
    op.drop_table("builds")
    op.drop_index("ix_users_username", table_name="users")
    op.drop_index("ix_users_email", table_name="users")
    op.drop_table("users")
    op.drop_index("ix_price_history_part_recorded", table_name="price_history")
    op.drop_table("price_history")
    op.drop_index("ix_retailer_prices_part_region", table_name="retailer_prices")
    op.drop_table("retailer_prices")
    op.drop_index("ix_parts_specs_gin", table_name="parts")
    op.drop_index("ix_parts_category_brand", table_name="parts")
    op.drop_index("ix_parts_brand", table_name="parts")
    op.drop_index("ix_parts_category", table_name="parts")
    op.drop_table("parts")

    sa.Enum(name="compatibility_status_enum").drop(op.get_bind(), checkfirst=True)
    sa.Enum(name="build_mode_enum").drop(op.get_bind(), checkfirst=True)
    sa.Enum(name="user_role_enum").drop(op.get_bind(), checkfirst=True)
    sa.Enum(name="part_category_enum").drop(op.get_bind(), checkfirst=True)

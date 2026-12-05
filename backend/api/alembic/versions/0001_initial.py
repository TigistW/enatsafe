"""initial

Revision ID: 0001_initial
Revises: 
Create Date: 2026-12-04
"""
from alembic import op
import sqlalchemy as sa

revision = '0001_initial'
down_revision = None
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        'services',
        sa.Column('id', sa.Integer(), primary_key=True),
        sa.Column('external_id', sa.String(length=64), nullable=True),
        sa.Column('type', sa.String(length=50), nullable=False),
        sa.Column('name_en', sa.String(length=255), nullable=False),
        sa.Column('name_am', sa.String(length=255), nullable=True),
        sa.Column('description', sa.Text(), nullable=True),
        sa.Column('lat', sa.Float(), nullable=False),
        sa.Column('lng', sa.Float(), nullable=False),
        sa.Column('phone', sa.String(length=50), nullable=True),
        sa.Column('hours', sa.String(length=255), nullable=True),
        sa.Column('languages', sa.String(length=255), nullable=True),
        sa.Column('cost', sa.String(length=100), nullable=True),
        sa.Column('verified', sa.Boolean(), nullable=False, server_default=sa.text('false')),
        sa.Column('verified_at', sa.DateTime(timezone=True), nullable=True),
        sa.Column('is_fictional', sa.Boolean(), nullable=False, server_default=sa.text('true')),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index('ix_services_external_id', 'services', ['external_id'], unique=True)
    op.create_index('ix_services_type', 'services', ['type'])
    op.create_index('ix_services_id', 'services', ['id'])

    op.create_table(
        'providers',
        sa.Column('id', sa.Integer(), primary_key=True),
        sa.Column('username', sa.String(length=100), nullable=False),
        sa.Column('password_hash', sa.String(length=255), nullable=False),
        sa.Column('service_id', sa.Integer(), sa.ForeignKey('services.id'), nullable=True),
        sa.Column('role', sa.String(length=30), nullable=False, server_default='provider'),
        sa.Column('is_active', sa.Boolean(), nullable=False, server_default=sa.text('true')),
        sa.Column('is_demo', sa.Boolean(), nullable=False, server_default=sa.text('true')),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index('ix_providers_username', 'providers', ['username'], unique=True)
    op.create_index('ix_providers_id', 'providers', ['id'])

    op.create_table(
        'referrals',
        sa.Column('id', sa.Integer(), primary_key=True),
        sa.Column('code_hash', sa.String(length=128), nullable=False),
        sa.Column('service_id', sa.Integer(), sa.ForeignKey('services.id'), nullable=False),
        sa.Column('consented_fields_encrypted', sa.Text(), nullable=True),
        sa.Column('status', sa.String(length=30), nullable=False, server_default='sent'),
        sa.Column('is_demo', sa.Boolean(), nullable=False, server_default=sa.text('true')),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index('ix_referrals_code_hash', 'referrals', ['code_hash'], unique=True)
    op.create_index('ix_referrals_service_id', 'referrals', ['service_id'])
    op.create_index('ix_referrals_status', 'referrals', ['status'])
    op.create_index('ix_referrals_created_at', 'referrals', ['created_at'])
    op.create_index('ix_referrals_id', 'referrals', ['id'])

    op.create_table(
        'alerts',
        sa.Column('id', sa.Integer(), primary_key=True),
        sa.Column('code', sa.String(length=32), nullable=False),
        sa.Column('client_token', sa.String(length=128), nullable=True),
        sa.Column('lat_enc', sa.Text(), nullable=False),
        sa.Column('lng_enc', sa.Text(), nullable=False),
        sa.Column('accuracy_m', sa.Float(), nullable=True),
        sa.Column('captured_at', sa.DateTime(timezone=True), nullable=True),
        sa.Column('status', sa.String(length=30), nullable=False, server_default='received'),
        sa.Column('contact_encrypted', sa.Text(), nullable=True),
        sa.Column('created_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('updated_at', sa.DateTime(timezone=True), nullable=False),
        sa.Column('closed_at', sa.DateTime(timezone=True), nullable=True),
        sa.Column('location_purged_at', sa.DateTime(timezone=True), nullable=True),
    )
    op.create_index('ix_alerts_code', 'alerts', ['code'], unique=True)
    op.create_index('ix_alerts_client_token', 'alerts', ['client_token'], unique=True)
    op.create_index('ix_alerts_status', 'alerts', ['status'])
    op.create_index('ix_alerts_id', 'alerts', ['id'])


def downgrade() -> None:
    op.drop_table('alerts')
    op.drop_table('referrals')
    op.drop_table('providers')
    op.drop_table('services')

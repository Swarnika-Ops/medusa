--
-- PostgreSQL database dump
--

-- Dumped from database version 17.4 (Debian 17.4-1.pgdg120+2)
-- Dumped by pg_dump version 17.4 (Debian 17.4-1.pgdg120+2)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: claim_reason_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.claim_reason_enum AS ENUM (
    'missing_item',
    'wrong_item',
    'production_failure',
    'other'
);


ALTER TYPE public.claim_reason_enum OWNER TO postgres;

--
-- Name: order_claim_type_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.order_claim_type_enum AS ENUM (
    'refund',
    'replace'
);


ALTER TYPE public.order_claim_type_enum OWNER TO postgres;

--
-- Name: order_status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.order_status_enum AS ENUM (
    'pending',
    'completed',
    'draft',
    'archived',
    'canceled',
    'requires_action'
);


ALTER TYPE public.order_status_enum OWNER TO postgres;

--
-- Name: return_status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.return_status_enum AS ENUM (
    'open',
    'requested',
    'received',
    'partially_received',
    'canceled'
);


ALTER TYPE public.return_status_enum OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: account_holder; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.account_holder (
    id text NOT NULL,
    provider_id text NOT NULL,
    external_id text NOT NULL,
    email text,
    data jsonb DEFAULT '{}'::jsonb NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.account_holder OWNER TO postgres;

--
-- Name: api_key; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.api_key (
    id text NOT NULL,
    token text NOT NULL,
    salt text NOT NULL,
    redacted text NOT NULL,
    title text NOT NULL,
    type text NOT NULL,
    last_used_at timestamp with time zone,
    created_by text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    revoked_by text,
    revoked_at timestamp with time zone,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT api_key_type_check CHECK ((type = ANY (ARRAY['publishable'::text, 'secret'::text])))
);


ALTER TABLE public.api_key OWNER TO postgres;

--
-- Name: application_method_buy_rules; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.application_method_buy_rules (
    application_method_id text NOT NULL,
    promotion_rule_id text NOT NULL
);


ALTER TABLE public.application_method_buy_rules OWNER TO postgres;

--
-- Name: application_method_target_rules; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.application_method_target_rules (
    application_method_id text NOT NULL,
    promotion_rule_id text NOT NULL
);


ALTER TABLE public.application_method_target_rules OWNER TO postgres;

--
-- Name: auth_identity; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.auth_identity (
    id text NOT NULL,
    app_metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.auth_identity OWNER TO postgres;

--
-- Name: capture; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.capture (
    id text NOT NULL,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    payment_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    created_by text,
    metadata jsonb
);


ALTER TABLE public.capture OWNER TO postgres;

--
-- Name: cart; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart (
    id text NOT NULL,
    region_id text,
    customer_id text,
    sales_channel_id text,
    email text,
    currency_code text NOT NULL,
    shipping_address_id text,
    billing_address_id text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    completed_at timestamp with time zone
);


ALTER TABLE public.cart OWNER TO postgres;

--
-- Name: cart_address; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_address (
    id text NOT NULL,
    customer_id text,
    company text,
    first_name text,
    last_name text,
    address_1 text,
    address_2 text,
    city text,
    country_code text,
    province text,
    postal_code text,
    phone text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.cart_address OWNER TO postgres;

--
-- Name: cart_line_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_line_item (
    id text NOT NULL,
    cart_id text NOT NULL,
    title text NOT NULL,
    subtitle text,
    thumbnail text,
    quantity integer NOT NULL,
    variant_id text,
    product_id text,
    product_title text,
    product_description text,
    product_subtitle text,
    product_type text,
    product_collection text,
    product_handle text,
    variant_sku text,
    variant_barcode text,
    variant_title text,
    variant_option_values jsonb,
    requires_shipping boolean DEFAULT true NOT NULL,
    is_discountable boolean DEFAULT true NOT NULL,
    is_tax_inclusive boolean DEFAULT false NOT NULL,
    compare_at_unit_price numeric,
    raw_compare_at_unit_price jsonb,
    unit_price numeric NOT NULL,
    raw_unit_price jsonb NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    product_type_id text,
    is_custom_price boolean DEFAULT false NOT NULL,
    is_giftcard boolean DEFAULT false NOT NULL,
    CONSTRAINT cart_line_item_unit_price_check CHECK ((unit_price >= (0)::numeric))
);


ALTER TABLE public.cart_line_item OWNER TO postgres;

--
-- Name: cart_line_item_adjustment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_line_item_adjustment (
    id text NOT NULL,
    description text,
    promotion_id text,
    code text,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    provider_id text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    item_id text,
    CONSTRAINT cart_line_item_adjustment_check CHECK ((amount >= (0)::numeric))
);


ALTER TABLE public.cart_line_item_adjustment OWNER TO postgres;

--
-- Name: cart_line_item_tax_line; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_line_item_tax_line (
    id text NOT NULL,
    description text,
    tax_rate_id text,
    code text NOT NULL,
    rate real NOT NULL,
    provider_id text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    item_id text
);


ALTER TABLE public.cart_line_item_tax_line OWNER TO postgres;

--
-- Name: cart_payment_collection; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_payment_collection (
    cart_id character varying(255) NOT NULL,
    payment_collection_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.cart_payment_collection OWNER TO postgres;

--
-- Name: cart_promotion; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_promotion (
    cart_id character varying(255) NOT NULL,
    promotion_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.cart_promotion OWNER TO postgres;

--
-- Name: cart_shipping_method; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_shipping_method (
    id text NOT NULL,
    cart_id text NOT NULL,
    name text NOT NULL,
    description jsonb,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    is_tax_inclusive boolean DEFAULT false NOT NULL,
    shipping_option_id text,
    data jsonb,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT cart_shipping_method_check CHECK ((amount >= (0)::numeric))
);


ALTER TABLE public.cart_shipping_method OWNER TO postgres;

--
-- Name: cart_shipping_method_adjustment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_shipping_method_adjustment (
    id text NOT NULL,
    description text,
    promotion_id text,
    code text,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    provider_id text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    shipping_method_id text
);


ALTER TABLE public.cart_shipping_method_adjustment OWNER TO postgres;

--
-- Name: cart_shipping_method_tax_line; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cart_shipping_method_tax_line (
    id text NOT NULL,
    description text,
    tax_rate_id text,
    code text NOT NULL,
    rate real NOT NULL,
    provider_id text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    shipping_method_id text
);


ALTER TABLE public.cart_shipping_method_tax_line OWNER TO postgres;

--
-- Name: credit_line; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.credit_line (
    id text NOT NULL,
    cart_id text NOT NULL,
    reference text,
    reference_id text,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.credit_line OWNER TO postgres;

--
-- Name: currency; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.currency (
    code text NOT NULL,
    symbol text NOT NULL,
    symbol_native text NOT NULL,
    decimal_digits integer DEFAULT 0 NOT NULL,
    rounding numeric DEFAULT 0 NOT NULL,
    raw_rounding jsonb NOT NULL,
    name text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.currency OWNER TO postgres;

--
-- Name: customer; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customer (
    id text NOT NULL,
    company_name text,
    first_name text,
    last_name text,
    email text,
    phone text,
    has_account boolean DEFAULT false NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    created_by text
);


ALTER TABLE public.customer OWNER TO postgres;

--
-- Name: customer_account_holder; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customer_account_holder (
    customer_id character varying(255) NOT NULL,
    account_holder_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.customer_account_holder OWNER TO postgres;

--
-- Name: customer_address; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customer_address (
    id text NOT NULL,
    customer_id text NOT NULL,
    address_name text,
    is_default_shipping boolean DEFAULT false NOT NULL,
    is_default_billing boolean DEFAULT false NOT NULL,
    company text,
    first_name text,
    last_name text,
    address_1 text,
    address_2 text,
    city text,
    country_code text,
    province text,
    postal_code text,
    phone text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.customer_address OWNER TO postgres;

--
-- Name: customer_group; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customer_group (
    id text NOT NULL,
    name text NOT NULL,
    metadata jsonb,
    created_by text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.customer_group OWNER TO postgres;

--
-- Name: customer_group_customer; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.customer_group_customer (
    id text NOT NULL,
    customer_id text NOT NULL,
    customer_group_id text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    deleted_at timestamp with time zone
);


ALTER TABLE public.customer_group_customer OWNER TO postgres;

--
-- Name: fulfillment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fulfillment (
    id text NOT NULL,
    location_id text NOT NULL,
    packed_at timestamp with time zone,
    shipped_at timestamp with time zone,
    delivered_at timestamp with time zone,
    canceled_at timestamp with time zone,
    data jsonb,
    provider_id text,
    shipping_option_id text,
    metadata jsonb,
    delivery_address_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    marked_shipped_by text,
    created_by text,
    requires_shipping boolean DEFAULT true NOT NULL
);


ALTER TABLE public.fulfillment OWNER TO postgres;

--
-- Name: fulfillment_address; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fulfillment_address (
    id text NOT NULL,
    company text,
    first_name text,
    last_name text,
    address_1 text,
    address_2 text,
    city text,
    country_code text,
    province text,
    postal_code text,
    phone text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.fulfillment_address OWNER TO postgres;

--
-- Name: fulfillment_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fulfillment_item (
    id text NOT NULL,
    title text NOT NULL,
    sku text NOT NULL,
    barcode text NOT NULL,
    quantity numeric NOT NULL,
    raw_quantity jsonb NOT NULL,
    line_item_id text,
    inventory_item_id text,
    fulfillment_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.fulfillment_item OWNER TO postgres;

--
-- Name: fulfillment_label; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fulfillment_label (
    id text NOT NULL,
    tracking_number text NOT NULL,
    tracking_url text NOT NULL,
    label_url text NOT NULL,
    fulfillment_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.fulfillment_label OWNER TO postgres;

--
-- Name: fulfillment_provider; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fulfillment_provider (
    id text NOT NULL,
    is_enabled boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.fulfillment_provider OWNER TO postgres;

--
-- Name: fulfillment_set; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fulfillment_set (
    id text NOT NULL,
    name text NOT NULL,
    type text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.fulfillment_set OWNER TO postgres;

--
-- Name: geo_zone; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.geo_zone (
    id text NOT NULL,
    type text DEFAULT 'country'::text NOT NULL,
    country_code text NOT NULL,
    province_code text,
    city text,
    service_zone_id text NOT NULL,
    postal_expression jsonb,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT geo_zone_type_check CHECK ((type = ANY (ARRAY['country'::text, 'province'::text, 'city'::text, 'zip'::text])))
);


ALTER TABLE public.geo_zone OWNER TO postgres;

--
-- Name: image; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.image (
    id text NOT NULL,
    url text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    rank integer DEFAULT 0 NOT NULL,
    product_id text NOT NULL
);


ALTER TABLE public.image OWNER TO postgres;

--
-- Name: inventory_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.inventory_item (
    id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    sku text,
    origin_country text,
    hs_code text,
    mid_code text,
    material text,
    weight integer,
    length integer,
    height integer,
    width integer,
    requires_shipping boolean DEFAULT true NOT NULL,
    description text,
    title text,
    thumbnail text,
    metadata jsonb
);


ALTER TABLE public.inventory_item OWNER TO postgres;

--
-- Name: inventory_level; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.inventory_level (
    id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    inventory_item_id text NOT NULL,
    location_id text NOT NULL,
    stocked_quantity numeric DEFAULT 0 NOT NULL,
    reserved_quantity numeric DEFAULT 0 NOT NULL,
    incoming_quantity numeric DEFAULT 0 NOT NULL,
    metadata jsonb,
    raw_stocked_quantity jsonb,
    raw_reserved_quantity jsonb,
    raw_incoming_quantity jsonb
);


ALTER TABLE public.inventory_level OWNER TO postgres;

--
-- Name: invite; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.invite (
    id text NOT NULL,
    email text NOT NULL,
    accepted boolean DEFAULT false NOT NULL,
    token text NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.invite OWNER TO postgres;

--
-- Name: link_module_migrations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.link_module_migrations (
    id integer NOT NULL,
    table_name character varying(255) NOT NULL,
    link_descriptor jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.link_module_migrations OWNER TO postgres;

--
-- Name: link_module_migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.link_module_migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.link_module_migrations_id_seq OWNER TO postgres;

--
-- Name: link_module_migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.link_module_migrations_id_seq OWNED BY public.link_module_migrations.id;


--
-- Name: location_fulfillment_provider; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.location_fulfillment_provider (
    stock_location_id character varying(255) NOT NULL,
    fulfillment_provider_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.location_fulfillment_provider OWNER TO postgres;

--
-- Name: location_fulfillment_set; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.location_fulfillment_set (
    stock_location_id character varying(255) NOT NULL,
    fulfillment_set_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.location_fulfillment_set OWNER TO postgres;

--
-- Name: mikro_orm_migrations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mikro_orm_migrations (
    id integer NOT NULL,
    name character varying(255),
    executed_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.mikro_orm_migrations OWNER TO postgres;

--
-- Name: mikro_orm_migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.mikro_orm_migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.mikro_orm_migrations_id_seq OWNER TO postgres;

--
-- Name: mikro_orm_migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.mikro_orm_migrations_id_seq OWNED BY public.mikro_orm_migrations.id;


--
-- Name: notification; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notification (
    id text NOT NULL,
    "to" text NOT NULL,
    channel text NOT NULL,
    template text NOT NULL,
    data jsonb,
    trigger_type text,
    resource_id text,
    resource_type text,
    receiver_id text,
    original_notification_id text,
    idempotency_key text,
    external_id text,
    provider_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    status text DEFAULT 'pending'::text NOT NULL,
    CONSTRAINT notification_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'success'::text, 'failure'::text])))
);


ALTER TABLE public.notification OWNER TO postgres;

--
-- Name: notification_provider; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notification_provider (
    id text NOT NULL,
    handle text NOT NULL,
    name text NOT NULL,
    is_enabled boolean DEFAULT true NOT NULL,
    channels text[] DEFAULT '{}'::text[] NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.notification_provider OWNER TO postgres;

--
-- Name: order; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."order" (
    id text NOT NULL,
    region_id text,
    display_id integer,
    customer_id text,
    version integer DEFAULT 1 NOT NULL,
    sales_channel_id text,
    status public.order_status_enum DEFAULT 'pending'::public.order_status_enum NOT NULL,
    is_draft_order boolean DEFAULT false NOT NULL,
    email text,
    currency_code text NOT NULL,
    shipping_address_id text,
    billing_address_id text,
    no_notification boolean,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    canceled_at timestamp with time zone
);


ALTER TABLE public."order" OWNER TO postgres;

--
-- Name: order_address; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_address (
    id text NOT NULL,
    customer_id text,
    company text,
    first_name text,
    last_name text,
    address_1 text,
    address_2 text,
    city text,
    country_code text,
    province text,
    postal_code text,
    phone text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_address OWNER TO postgres;

--
-- Name: order_cart; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_cart (
    order_id character varying(255) NOT NULL,
    cart_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_cart OWNER TO postgres;

--
-- Name: order_change; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_change (
    id text NOT NULL,
    order_id text NOT NULL,
    version integer NOT NULL,
    description text,
    status text DEFAULT 'pending'::text NOT NULL,
    internal_note text,
    created_by text,
    requested_by text,
    requested_at timestamp with time zone,
    confirmed_by text,
    confirmed_at timestamp with time zone,
    declined_by text,
    declined_reason text,
    metadata jsonb,
    declined_at timestamp with time zone,
    canceled_by text,
    canceled_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    change_type text,
    deleted_at timestamp with time zone,
    return_id text,
    claim_id text,
    exchange_id text,
    CONSTRAINT order_change_status_check CHECK ((status = ANY (ARRAY['confirmed'::text, 'declined'::text, 'requested'::text, 'pending'::text, 'canceled'::text])))
);


ALTER TABLE public.order_change OWNER TO postgres;

--
-- Name: order_change_action; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_change_action (
    id text NOT NULL,
    order_id text,
    version integer,
    ordering bigint NOT NULL,
    order_change_id text,
    reference text,
    reference_id text,
    action text NOT NULL,
    details jsonb,
    amount numeric,
    raw_amount jsonb,
    internal_note text,
    applied boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    return_id text,
    claim_id text,
    exchange_id text
);


ALTER TABLE public.order_change_action OWNER TO postgres;

--
-- Name: order_change_action_ordering_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.order_change_action_ordering_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.order_change_action_ordering_seq OWNER TO postgres;

--
-- Name: order_change_action_ordering_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.order_change_action_ordering_seq OWNED BY public.order_change_action.ordering;


--
-- Name: order_claim; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_claim (
    id text NOT NULL,
    order_id text NOT NULL,
    return_id text,
    order_version integer NOT NULL,
    display_id integer NOT NULL,
    type public.order_claim_type_enum NOT NULL,
    no_notification boolean,
    refund_amount numeric,
    raw_refund_amount jsonb,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    canceled_at timestamp with time zone,
    created_by text
);


ALTER TABLE public.order_claim OWNER TO postgres;

--
-- Name: order_claim_display_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.order_claim_display_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.order_claim_display_id_seq OWNER TO postgres;

--
-- Name: order_claim_display_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.order_claim_display_id_seq OWNED BY public.order_claim.display_id;


--
-- Name: order_claim_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_claim_item (
    id text NOT NULL,
    claim_id text NOT NULL,
    item_id text NOT NULL,
    is_additional_item boolean DEFAULT false NOT NULL,
    reason public.claim_reason_enum,
    quantity numeric NOT NULL,
    raw_quantity jsonb NOT NULL,
    note text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_claim_item OWNER TO postgres;

--
-- Name: order_claim_item_image; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_claim_item_image (
    id text NOT NULL,
    claim_item_id text NOT NULL,
    url text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_claim_item_image OWNER TO postgres;

--
-- Name: order_credit_line; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_credit_line (
    id text NOT NULL,
    order_id text NOT NULL,
    reference text,
    reference_id text,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_credit_line OWNER TO postgres;

--
-- Name: order_display_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.order_display_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.order_display_id_seq OWNER TO postgres;

--
-- Name: order_display_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.order_display_id_seq OWNED BY public."order".display_id;


--
-- Name: order_exchange; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_exchange (
    id text NOT NULL,
    order_id text NOT NULL,
    return_id text,
    order_version integer NOT NULL,
    display_id integer NOT NULL,
    no_notification boolean,
    allow_backorder boolean DEFAULT false NOT NULL,
    difference_due numeric,
    raw_difference_due jsonb,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    canceled_at timestamp with time zone,
    created_by text
);


ALTER TABLE public.order_exchange OWNER TO postgres;

--
-- Name: order_exchange_display_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.order_exchange_display_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.order_exchange_display_id_seq OWNER TO postgres;

--
-- Name: order_exchange_display_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.order_exchange_display_id_seq OWNED BY public.order_exchange.display_id;


--
-- Name: order_exchange_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_exchange_item (
    id text NOT NULL,
    exchange_id text NOT NULL,
    item_id text NOT NULL,
    quantity numeric NOT NULL,
    raw_quantity jsonb NOT NULL,
    note text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_exchange_item OWNER TO postgres;

--
-- Name: order_fulfillment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_fulfillment (
    order_id character varying(255) NOT NULL,
    fulfillment_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_fulfillment OWNER TO postgres;

--
-- Name: order_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_item (
    id text NOT NULL,
    order_id text NOT NULL,
    version integer NOT NULL,
    item_id text NOT NULL,
    quantity numeric NOT NULL,
    raw_quantity jsonb NOT NULL,
    fulfilled_quantity numeric NOT NULL,
    raw_fulfilled_quantity jsonb NOT NULL,
    shipped_quantity numeric NOT NULL,
    raw_shipped_quantity jsonb NOT NULL,
    return_requested_quantity numeric NOT NULL,
    raw_return_requested_quantity jsonb NOT NULL,
    return_received_quantity numeric NOT NULL,
    raw_return_received_quantity jsonb NOT NULL,
    return_dismissed_quantity numeric NOT NULL,
    raw_return_dismissed_quantity jsonb NOT NULL,
    written_off_quantity numeric NOT NULL,
    raw_written_off_quantity jsonb NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    delivered_quantity numeric DEFAULT 0 NOT NULL,
    raw_delivered_quantity jsonb NOT NULL,
    unit_price numeric,
    raw_unit_price jsonb,
    compare_at_unit_price numeric,
    raw_compare_at_unit_price jsonb
);


ALTER TABLE public.order_item OWNER TO postgres;

--
-- Name: order_line_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_line_item (
    id text NOT NULL,
    totals_id text,
    title text NOT NULL,
    subtitle text,
    thumbnail text,
    variant_id text,
    product_id text,
    product_title text,
    product_description text,
    product_subtitle text,
    product_type text,
    product_collection text,
    product_handle text,
    variant_sku text,
    variant_barcode text,
    variant_title text,
    variant_option_values jsonb,
    requires_shipping boolean DEFAULT true NOT NULL,
    is_discountable boolean DEFAULT true NOT NULL,
    is_tax_inclusive boolean DEFAULT false NOT NULL,
    compare_at_unit_price numeric,
    raw_compare_at_unit_price jsonb,
    unit_price numeric NOT NULL,
    raw_unit_price jsonb NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    is_custom_price boolean DEFAULT false NOT NULL,
    product_type_id text,
    is_giftcard boolean DEFAULT false NOT NULL
);


ALTER TABLE public.order_line_item OWNER TO postgres;

--
-- Name: order_line_item_adjustment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_line_item_adjustment (
    id text NOT NULL,
    description text,
    promotion_id text,
    code text,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    provider_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    item_id text NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_line_item_adjustment OWNER TO postgres;

--
-- Name: order_line_item_tax_line; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_line_item_tax_line (
    id text NOT NULL,
    description text,
    tax_rate_id text,
    code text NOT NULL,
    rate numeric NOT NULL,
    raw_rate jsonb NOT NULL,
    provider_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    item_id text NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_line_item_tax_line OWNER TO postgres;

--
-- Name: order_payment_collection; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_payment_collection (
    order_id character varying(255) NOT NULL,
    payment_collection_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_payment_collection OWNER TO postgres;

--
-- Name: order_promotion; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_promotion (
    order_id character varying(255) NOT NULL,
    promotion_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_promotion OWNER TO postgres;

--
-- Name: order_shipping; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_shipping (
    id text NOT NULL,
    order_id text NOT NULL,
    version integer NOT NULL,
    shipping_method_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    return_id text,
    claim_id text,
    exchange_id text
);


ALTER TABLE public.order_shipping OWNER TO postgres;

--
-- Name: order_shipping_method; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_shipping_method (
    id text NOT NULL,
    name text NOT NULL,
    description jsonb,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    is_tax_inclusive boolean DEFAULT false NOT NULL,
    shipping_option_id text,
    data jsonb,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    is_custom_amount boolean DEFAULT false NOT NULL
);


ALTER TABLE public.order_shipping_method OWNER TO postgres;

--
-- Name: order_shipping_method_adjustment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_shipping_method_adjustment (
    id text NOT NULL,
    description text,
    promotion_id text,
    code text,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    provider_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    shipping_method_id text NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_shipping_method_adjustment OWNER TO postgres;

--
-- Name: order_shipping_method_tax_line; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_shipping_method_tax_line (
    id text NOT NULL,
    description text,
    tax_rate_id text,
    code text NOT NULL,
    rate numeric NOT NULL,
    raw_rate jsonb NOT NULL,
    provider_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    shipping_method_id text NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_shipping_method_tax_line OWNER TO postgres;

--
-- Name: order_summary; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_summary (
    id text NOT NULL,
    order_id text NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    totals jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.order_summary OWNER TO postgres;

--
-- Name: order_transaction; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_transaction (
    id text NOT NULL,
    order_id text NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    currency_code text NOT NULL,
    reference text,
    reference_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    return_id text,
    claim_id text,
    exchange_id text
);


ALTER TABLE public.order_transaction OWNER TO postgres;

--
-- Name: payment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.payment (
    id text NOT NULL,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    currency_code text NOT NULL,
    provider_id text NOT NULL,
    data jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    captured_at timestamp with time zone,
    canceled_at timestamp with time zone,
    payment_collection_id text NOT NULL,
    payment_session_id text NOT NULL,
    metadata jsonb
);


ALTER TABLE public.payment OWNER TO postgres;

--
-- Name: payment_collection; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.payment_collection (
    id text NOT NULL,
    currency_code text NOT NULL,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    authorized_amount numeric,
    raw_authorized_amount jsonb,
    captured_amount numeric,
    raw_captured_amount jsonb,
    refunded_amount numeric,
    raw_refunded_amount jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    completed_at timestamp with time zone,
    status text DEFAULT 'not_paid'::text NOT NULL,
    metadata jsonb,
    CONSTRAINT payment_collection_status_check CHECK ((status = ANY (ARRAY['not_paid'::text, 'awaiting'::text, 'authorized'::text, 'partially_authorized'::text, 'canceled'::text, 'failed'::text, 'completed'::text])))
);


ALTER TABLE public.payment_collection OWNER TO postgres;

--
-- Name: payment_collection_payment_providers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.payment_collection_payment_providers (
    payment_collection_id text NOT NULL,
    payment_provider_id text NOT NULL
);


ALTER TABLE public.payment_collection_payment_providers OWNER TO postgres;

--
-- Name: payment_provider; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.payment_provider (
    id text NOT NULL,
    is_enabled boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.payment_provider OWNER TO postgres;

--
-- Name: payment_session; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.payment_session (
    id text NOT NULL,
    currency_code text NOT NULL,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    provider_id text NOT NULL,
    data jsonb DEFAULT '{}'::jsonb NOT NULL,
    context jsonb,
    status text DEFAULT 'pending'::text NOT NULL,
    authorized_at timestamp with time zone,
    payment_collection_id text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT payment_session_status_check CHECK ((status = ANY (ARRAY['authorized'::text, 'captured'::text, 'pending'::text, 'requires_more'::text, 'error'::text, 'canceled'::text])))
);


ALTER TABLE public.payment_session OWNER TO postgres;

--
-- Name: price; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.price (
    id text NOT NULL,
    title text,
    price_set_id text NOT NULL,
    currency_code text NOT NULL,
    raw_amount jsonb NOT NULL,
    rules_count integer DEFAULT 0,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    price_list_id text,
    amount numeric NOT NULL,
    min_quantity integer,
    max_quantity integer
);


ALTER TABLE public.price OWNER TO postgres;

--
-- Name: price_list; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.price_list (
    id text NOT NULL,
    status text DEFAULT 'draft'::text NOT NULL,
    starts_at timestamp with time zone,
    ends_at timestamp with time zone,
    rules_count integer DEFAULT 0,
    title text NOT NULL,
    description text NOT NULL,
    type text DEFAULT 'sale'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT price_list_status_check CHECK ((status = ANY (ARRAY['active'::text, 'draft'::text]))),
    CONSTRAINT price_list_type_check CHECK ((type = ANY (ARRAY['sale'::text, 'override'::text])))
);


ALTER TABLE public.price_list OWNER TO postgres;

--
-- Name: price_list_rule; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.price_list_rule (
    id text NOT NULL,
    price_list_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    value jsonb,
    attribute text DEFAULT ''::text NOT NULL
);


ALTER TABLE public.price_list_rule OWNER TO postgres;

--
-- Name: price_preference; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.price_preference (
    id text NOT NULL,
    attribute text NOT NULL,
    value text,
    is_tax_inclusive boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.price_preference OWNER TO postgres;

--
-- Name: price_rule; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.price_rule (
    id text NOT NULL,
    value text NOT NULL,
    priority integer DEFAULT 0 NOT NULL,
    price_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    attribute text DEFAULT ''::text NOT NULL,
    operator text DEFAULT 'eq'::text NOT NULL,
    CONSTRAINT price_rule_operator_check CHECK ((operator = ANY (ARRAY['gte'::text, 'lte'::text, 'gt'::text, 'lt'::text, 'eq'::text])))
);


ALTER TABLE public.price_rule OWNER TO postgres;

--
-- Name: price_set; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.price_set (
    id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.price_set OWNER TO postgres;

--
-- Name: product; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product (
    id text NOT NULL,
    title text NOT NULL,
    handle text NOT NULL,
    subtitle text,
    description text,
    is_giftcard boolean DEFAULT false NOT NULL,
    status text DEFAULT 'draft'::text NOT NULL,
    thumbnail text,
    weight text,
    length text,
    height text,
    width text,
    origin_country text,
    hs_code text,
    mid_code text,
    material text,
    collection_id text,
    type_id text,
    discountable boolean DEFAULT true NOT NULL,
    external_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    metadata jsonb,
    CONSTRAINT product_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'proposed'::text, 'published'::text, 'rejected'::text])))
);


ALTER TABLE public.product OWNER TO postgres;

--
-- Name: product_category; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_category (
    id text NOT NULL,
    name text NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    handle text NOT NULL,
    mpath text NOT NULL,
    is_active boolean DEFAULT false NOT NULL,
    is_internal boolean DEFAULT false NOT NULL,
    rank integer DEFAULT 0 NOT NULL,
    parent_category_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    metadata jsonb
);


ALTER TABLE public.product_category OWNER TO postgres;

--
-- Name: product_category_product; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_category_product (
    product_id text NOT NULL,
    product_category_id text NOT NULL
);


ALTER TABLE public.product_category_product OWNER TO postgres;

--
-- Name: product_collection; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_collection (
    id text NOT NULL,
    title text NOT NULL,
    handle text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_collection OWNER TO postgres;

--
-- Name: product_option; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_option (
    id text NOT NULL,
    title text NOT NULL,
    product_id text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_option OWNER TO postgres;

--
-- Name: product_option_value; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_option_value (
    id text NOT NULL,
    value text NOT NULL,
    option_id text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_option_value OWNER TO postgres;

--
-- Name: product_sales_channel; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_sales_channel (
    product_id character varying(255) NOT NULL,
    sales_channel_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_sales_channel OWNER TO postgres;

--
-- Name: product_shipping_profile; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_shipping_profile (
    product_id character varying(255) NOT NULL,
    shipping_profile_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_shipping_profile OWNER TO postgres;

--
-- Name: product_tag; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_tag (
    id text NOT NULL,
    value text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_tag OWNER TO postgres;

--
-- Name: product_tags; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_tags (
    product_id text NOT NULL,
    product_tag_id text NOT NULL
);


ALTER TABLE public.product_tags OWNER TO postgres;

--
-- Name: product_type; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_type (
    id text NOT NULL,
    value text NOT NULL,
    metadata json,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_type OWNER TO postgres;

--
-- Name: product_variant; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_variant (
    id text NOT NULL,
    title text NOT NULL,
    sku text,
    barcode text,
    ean text,
    upc text,
    allow_backorder boolean DEFAULT false NOT NULL,
    manage_inventory boolean DEFAULT true NOT NULL,
    hs_code text,
    origin_country text,
    mid_code text,
    material text,
    weight integer,
    length integer,
    height integer,
    width integer,
    metadata jsonb,
    variant_rank integer DEFAULT 0,
    product_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_variant OWNER TO postgres;

--
-- Name: product_variant_inventory_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_variant_inventory_item (
    variant_id character varying(255) NOT NULL,
    inventory_item_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    required_quantity integer DEFAULT 1 NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_variant_inventory_item OWNER TO postgres;

--
-- Name: product_variant_option; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_variant_option (
    variant_id text NOT NULL,
    option_value_id text NOT NULL
);


ALTER TABLE public.product_variant_option OWNER TO postgres;

--
-- Name: product_variant_price_set; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_variant_price_set (
    variant_id character varying(255) NOT NULL,
    price_set_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.product_variant_price_set OWNER TO postgres;

--
-- Name: promotion; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.promotion (
    id text NOT NULL,
    code text NOT NULL,
    campaign_id text,
    is_automatic boolean DEFAULT false NOT NULL,
    type text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    status text DEFAULT 'draft'::text NOT NULL,
    CONSTRAINT promotion_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'active'::text, 'inactive'::text]))),
    CONSTRAINT promotion_type_check CHECK ((type = ANY (ARRAY['standard'::text, 'buyget'::text])))
);


ALTER TABLE public.promotion OWNER TO postgres;

--
-- Name: promotion_application_method; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.promotion_application_method (
    id text NOT NULL,
    value numeric,
    raw_value jsonb,
    max_quantity integer,
    apply_to_quantity integer,
    buy_rules_min_quantity integer,
    type text NOT NULL,
    target_type text NOT NULL,
    allocation text,
    promotion_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    currency_code text,
    CONSTRAINT promotion_application_method_allocation_check CHECK ((allocation = ANY (ARRAY['each'::text, 'across'::text]))),
    CONSTRAINT promotion_application_method_target_type_check CHECK ((target_type = ANY (ARRAY['order'::text, 'shipping_methods'::text, 'items'::text]))),
    CONSTRAINT promotion_application_method_type_check CHECK ((type = ANY (ARRAY['fixed'::text, 'percentage'::text])))
);


ALTER TABLE public.promotion_application_method OWNER TO postgres;

--
-- Name: promotion_campaign; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.promotion_campaign (
    id text NOT NULL,
    name text NOT NULL,
    description text,
    campaign_identifier text NOT NULL,
    starts_at timestamp with time zone,
    ends_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.promotion_campaign OWNER TO postgres;

--
-- Name: promotion_campaign_budget; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.promotion_campaign_budget (
    id text NOT NULL,
    type text NOT NULL,
    campaign_id text NOT NULL,
    "limit" numeric,
    raw_limit jsonb,
    used numeric DEFAULT 0 NOT NULL,
    raw_used jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    currency_code text,
    CONSTRAINT promotion_campaign_budget_type_check CHECK ((type = ANY (ARRAY['spend'::text, 'usage'::text])))
);


ALTER TABLE public.promotion_campaign_budget OWNER TO postgres;

--
-- Name: promotion_promotion_rule; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.promotion_promotion_rule (
    promotion_id text NOT NULL,
    promotion_rule_id text NOT NULL
);


ALTER TABLE public.promotion_promotion_rule OWNER TO postgres;

--
-- Name: promotion_rule; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.promotion_rule (
    id text NOT NULL,
    description text,
    attribute text NOT NULL,
    operator text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT promotion_rule_operator_check CHECK ((operator = ANY (ARRAY['gte'::text, 'lte'::text, 'gt'::text, 'lt'::text, 'eq'::text, 'ne'::text, 'in'::text])))
);


ALTER TABLE public.promotion_rule OWNER TO postgres;

--
-- Name: promotion_rule_value; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.promotion_rule_value (
    id text NOT NULL,
    promotion_rule_id text NOT NULL,
    value text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.promotion_rule_value OWNER TO postgres;

--
-- Name: provider_identity; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.provider_identity (
    id text NOT NULL,
    entity_id text NOT NULL,
    provider text NOT NULL,
    auth_identity_id text NOT NULL,
    user_metadata jsonb,
    provider_metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.provider_identity OWNER TO postgres;

--
-- Name: publishable_api_key_sales_channel; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.publishable_api_key_sales_channel (
    publishable_key_id character varying(255) NOT NULL,
    sales_channel_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.publishable_api_key_sales_channel OWNER TO postgres;

--
-- Name: refund; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.refund (
    id text NOT NULL,
    amount numeric NOT NULL,
    raw_amount jsonb NOT NULL,
    payment_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    created_by text,
    metadata jsonb,
    refund_reason_id text,
    note text
);


ALTER TABLE public.refund OWNER TO postgres;

--
-- Name: refund_reason; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.refund_reason (
    id text NOT NULL,
    label text NOT NULL,
    description text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.refund_reason OWNER TO postgres;

--
-- Name: region; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.region (
    id text NOT NULL,
    name text NOT NULL,
    currency_code text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    automatic_taxes boolean DEFAULT true NOT NULL
);


ALTER TABLE public.region OWNER TO postgres;

--
-- Name: region_country; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.region_country (
    iso_2 text NOT NULL,
    iso_3 text NOT NULL,
    num_code text NOT NULL,
    name text NOT NULL,
    display_name text NOT NULL,
    region_id text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.region_country OWNER TO postgres;

--
-- Name: region_payment_provider; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.region_payment_provider (
    region_id character varying(255) NOT NULL,
    payment_provider_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.region_payment_provider OWNER TO postgres;

--
-- Name: reservation_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.reservation_item (
    id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    line_item_id text,
    location_id text NOT NULL,
    quantity numeric NOT NULL,
    external_id text,
    description text,
    created_by text,
    metadata jsonb,
    inventory_item_id text NOT NULL,
    allow_backorder boolean DEFAULT false,
    raw_quantity jsonb
);


ALTER TABLE public.reservation_item OWNER TO postgres;

--
-- Name: return; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.return (
    id text NOT NULL,
    order_id text NOT NULL,
    claim_id text,
    exchange_id text,
    order_version integer NOT NULL,
    display_id integer NOT NULL,
    status public.return_status_enum DEFAULT 'open'::public.return_status_enum NOT NULL,
    no_notification boolean,
    refund_amount numeric,
    raw_refund_amount jsonb,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    received_at timestamp with time zone,
    canceled_at timestamp with time zone,
    location_id text,
    requested_at timestamp with time zone,
    created_by text
);


ALTER TABLE public.return OWNER TO postgres;

--
-- Name: return_display_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.return_display_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.return_display_id_seq OWNER TO postgres;

--
-- Name: return_display_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.return_display_id_seq OWNED BY public.return.display_id;


--
-- Name: return_fulfillment; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.return_fulfillment (
    return_id character varying(255) NOT NULL,
    fulfillment_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.return_fulfillment OWNER TO postgres;

--
-- Name: return_item; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.return_item (
    id text NOT NULL,
    return_id text NOT NULL,
    reason_id text,
    item_id text NOT NULL,
    quantity numeric NOT NULL,
    raw_quantity jsonb NOT NULL,
    received_quantity numeric DEFAULT 0 NOT NULL,
    raw_received_quantity jsonb NOT NULL,
    note text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    damaged_quantity numeric DEFAULT 0 NOT NULL,
    raw_damaged_quantity jsonb NOT NULL
);


ALTER TABLE public.return_item OWNER TO postgres;

--
-- Name: return_reason; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.return_reason (
    id character varying NOT NULL,
    value character varying NOT NULL,
    label character varying NOT NULL,
    description character varying,
    metadata jsonb,
    parent_return_reason_id character varying,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.return_reason OWNER TO postgres;

--
-- Name: sales_channel; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sales_channel (
    id text NOT NULL,
    name text NOT NULL,
    description text,
    is_disabled boolean DEFAULT false NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.sales_channel OWNER TO postgres;

--
-- Name: sales_channel_stock_location; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.sales_channel_stock_location (
    sales_channel_id character varying(255) NOT NULL,
    stock_location_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.sales_channel_stock_location OWNER TO postgres;

--
-- Name: script_migrations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.script_migrations (
    id integer NOT NULL,
    script_name character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    finished_at timestamp with time zone
);


ALTER TABLE public.script_migrations OWNER TO postgres;

--
-- Name: script_migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.script_migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.script_migrations_id_seq OWNER TO postgres;

--
-- Name: script_migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.script_migrations_id_seq OWNED BY public.script_migrations.id;


--
-- Name: service_zone; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.service_zone (
    id text NOT NULL,
    name text NOT NULL,
    metadata jsonb,
    fulfillment_set_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.service_zone OWNER TO postgres;

--
-- Name: shipping_option; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.shipping_option (
    id text NOT NULL,
    name text NOT NULL,
    price_type text DEFAULT 'flat'::text NOT NULL,
    service_zone_id text NOT NULL,
    shipping_profile_id text,
    provider_id text,
    data jsonb,
    metadata jsonb,
    shipping_option_type_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT shipping_option_price_type_check CHECK ((price_type = ANY (ARRAY['calculated'::text, 'flat'::text])))
);


ALTER TABLE public.shipping_option OWNER TO postgres;

--
-- Name: shipping_option_price_set; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.shipping_option_price_set (
    shipping_option_id character varying(255) NOT NULL,
    price_set_id character varying(255) NOT NULL,
    id character varying(255) NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.shipping_option_price_set OWNER TO postgres;

--
-- Name: shipping_option_rule; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.shipping_option_rule (
    id text NOT NULL,
    attribute text NOT NULL,
    operator text NOT NULL,
    value jsonb,
    shipping_option_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    CONSTRAINT shipping_option_rule_operator_check CHECK ((operator = ANY (ARRAY['in'::text, 'eq'::text, 'ne'::text, 'gt'::text, 'gte'::text, 'lt'::text, 'lte'::text, 'nin'::text])))
);


ALTER TABLE public.shipping_option_rule OWNER TO postgres;

--
-- Name: shipping_option_type; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.shipping_option_type (
    id text NOT NULL,
    label text NOT NULL,
    description text,
    code text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.shipping_option_type OWNER TO postgres;

--
-- Name: shipping_profile; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.shipping_profile (
    id text NOT NULL,
    name text NOT NULL,
    type text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.shipping_profile OWNER TO postgres;

--
-- Name: stock_location; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stock_location (
    id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    name text NOT NULL,
    address_id text,
    metadata jsonb
);


ALTER TABLE public.stock_location OWNER TO postgres;

--
-- Name: stock_location_address; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.stock_location_address (
    id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    address_1 text NOT NULL,
    address_2 text,
    company text,
    city text,
    country_code text NOT NULL,
    phone text,
    province text,
    postal_code text,
    metadata jsonb
);


ALTER TABLE public.stock_location_address OWNER TO postgres;

--
-- Name: store; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.store (
    id text NOT NULL,
    name text DEFAULT 'Medusa Store'::text NOT NULL,
    default_sales_channel_id text,
    default_region_id text,
    default_location_id text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.store OWNER TO postgres;

--
-- Name: store_currency; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.store_currency (
    id text NOT NULL,
    currency_code text NOT NULL,
    is_default boolean DEFAULT false NOT NULL,
    store_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.store_currency OWNER TO postgres;

--
-- Name: tax_provider; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tax_provider (
    id text NOT NULL,
    is_enabled boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public.tax_provider OWNER TO postgres;

--
-- Name: tax_rate; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tax_rate (
    id text NOT NULL,
    rate real,
    code text NOT NULL,
    name text NOT NULL,
    is_default boolean DEFAULT false NOT NULL,
    is_combinable boolean DEFAULT false NOT NULL,
    tax_region_id text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    deleted_at timestamp with time zone
);


ALTER TABLE public.tax_rate OWNER TO postgres;

--
-- Name: tax_rate_rule; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tax_rate_rule (
    id text NOT NULL,
    tax_rate_id text NOT NULL,
    reference_id text NOT NULL,
    reference text NOT NULL,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    deleted_at timestamp with time zone
);


ALTER TABLE public.tax_rate_rule OWNER TO postgres;

--
-- Name: tax_region; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tax_region (
    id text NOT NULL,
    provider_id text,
    country_code text NOT NULL,
    province_code text,
    parent_id text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    created_by text,
    deleted_at timestamp with time zone,
    CONSTRAINT "CK_tax_region_country_top_level" CHECK (((parent_id IS NULL) OR (province_code IS NOT NULL))),
    CONSTRAINT "CK_tax_region_provider_top_level" CHECK (((parent_id IS NULL) OR (provider_id IS NULL)))
);


ALTER TABLE public.tax_region OWNER TO postgres;

--
-- Name: user; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public."user" (
    id text NOT NULL,
    first_name text,
    last_name text,
    email text NOT NULL,
    avatar_url text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


ALTER TABLE public."user" OWNER TO postgres;

--
-- Name: workflow_execution; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.workflow_execution (
    id character varying NOT NULL,
    workflow_id character varying NOT NULL,
    transaction_id character varying NOT NULL,
    execution jsonb,
    context jsonb,
    state character varying NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    deleted_at timestamp without time zone,
    retention_time integer,
    run_id text DEFAULT '01JWV4SNTDRYX43F5JBW1YGZEH'::text NOT NULL
);


ALTER TABLE public.workflow_execution OWNER TO postgres;

--
-- Name: link_module_migrations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.link_module_migrations ALTER COLUMN id SET DEFAULT nextval('public.link_module_migrations_id_seq'::regclass);


--
-- Name: mikro_orm_migrations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mikro_orm_migrations ALTER COLUMN id SET DEFAULT nextval('public.mikro_orm_migrations_id_seq'::regclass);


--
-- Name: order display_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."order" ALTER COLUMN display_id SET DEFAULT nextval('public.order_display_id_seq'::regclass);


--
-- Name: order_change_action ordering; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_change_action ALTER COLUMN ordering SET DEFAULT nextval('public.order_change_action_ordering_seq'::regclass);


--
-- Name: order_claim display_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_claim ALTER COLUMN display_id SET DEFAULT nextval('public.order_claim_display_id_seq'::regclass);


--
-- Name: order_exchange display_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_exchange ALTER COLUMN display_id SET DEFAULT nextval('public.order_exchange_display_id_seq'::regclass);


--
-- Name: return display_id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return ALTER COLUMN display_id SET DEFAULT nextval('public.return_display_id_seq'::regclass);


--
-- Name: script_migrations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.script_migrations ALTER COLUMN id SET DEFAULT nextval('public.script_migrations_id_seq'::regclass);


--
-- Data for Name: account_holder; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.account_holder (id, provider_id, external_id, email, data, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: api_key; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.api_key (id, token, salt, redacted, title, type, last_used_at, created_by, created_at, revoked_by, revoked_at, updated_at, deleted_at) FROM stdin;
apk_01JWV4TSGAH4MMF9MAYTD05PM5	pk_7224f0ec2dc0e6774dce2fdc077a9e0c2c8a523c8033a62cae773f847f95c9fd		pk_722***9fd	Webshop	publishable	\N		2025-06-03 14:58:51.53+00	\N	\N	2025-06-03 14:58:51.53+00	\N
apk_01JWXEST16C42RXRSQQ202AXWP	pk_2c5665ed0b3f29edce178a2f66e82c3eec4a003241d511bcbf3dfef3d23d8c25		pk_2c5***c25	Mobile Shop	publishable	\N	user_01JWV57Q1RWWV4BFY71HGCNCK6	2025-06-04 12:31:33.927+00	\N	\N	2025-06-04 12:31:33.927+00	\N
\.


--
-- Data for Name: application_method_buy_rules; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.application_method_buy_rules (application_method_id, promotion_rule_id) FROM stdin;
\.


--
-- Data for Name: application_method_target_rules; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.application_method_target_rules (application_method_id, promotion_rule_id) FROM stdin;
\.


--
-- Data for Name: auth_identity; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.auth_identity (id, app_metadata, created_at, updated_at, deleted_at) FROM stdin;
authid_01JWV57PYF6ACA70S4WY9405EM	{"user_id": "user_01JWV57Q1RWWV4BFY71HGCNCK6"}	2025-06-03 15:05:54.896+00	2025-06-03 15:05:55.047+00	\N
authid_01JWVJMGSSZC3MGY2DTRYXRK3D	{"customer_id": null}	2025-06-03 19:00:06.073+00	2025-06-03 20:16:20.043+00	\N
authid_01JWX6GJ9V34BN9VCAMC7E4M50	{"customer_id": "cus_01JWX6GJCCYHFY953G0R84J9R4"}	2025-06-04 10:06:42.492+00	2025-06-04 10:06:42.595+00	\N
\.


--
-- Data for Name: capture; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.capture (id, amount, raw_amount, payment_id, created_at, updated_at, deleted_at, created_by, metadata) FROM stdin;
\.


--
-- Data for Name: cart; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart (id, region_id, customer_id, sales_channel_id, email, currency_code, shipping_address_id, billing_address_id, metadata, created_at, updated_at, deleted_at, completed_at) FROM stdin;
cart_01JWVJGK1553MKHQDRNMNFR4T1	reg_01JWV4TS6156VBKQ8GPVZ8ZH5M	cus_01JWVJMGWCRQYD1EXDSCDWA5G0	sc_01JWV4TGEKY1KA8QV18NEZMZQB	carl@stephen.com	eur	\N	\N	\N	2025-06-03 18:57:57.286+00	2025-06-03 19:00:06.436+00	\N	\N
\.


--
-- Data for Name: cart_address; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_address (id, customer_id, company, first_name, last_name, address_1, address_2, city, country_code, province, postal_code, phone, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: cart_line_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_line_item (id, cart_id, title, subtitle, thumbnail, quantity, variant_id, product_id, product_title, product_description, product_subtitle, product_type, product_collection, product_handle, variant_sku, variant_barcode, variant_title, variant_option_values, requires_shipping, is_discountable, is_tax_inclusive, compare_at_unit_price, raw_compare_at_unit_price, unit_price, raw_unit_price, metadata, created_at, updated_at, deleted_at, product_type_id, is_custom_price, is_giftcard) FROM stdin;
cali_01JWVJGKJCKZ9SM0RNQ9X036TN	cart_01JWVJGK1553MKHQDRNMNFR4T1	Medusa Shorts	L	https://medusa-public-images.s3.eu-west-1.amazonaws.com/shorts-vintage-front.png	1	variant_01JWV4TSQVCZGJG3S56F620CZN	prod_01JWV4TSJN1D77B7S37SCBA7YR	Medusa Shorts	Reimagine the feeling of classic shorts. With our cotton shorts, everyday essentials no longer have to be ordinary.	\N	\N	\N	shorts	SHORTS-L	\N	L	\N	t	t	f	\N	\N	10	{"value": "10", "precision": 20}	{}	2025-06-03 18:57:57.836+00	2025-06-03 20:15:09.319+00	2025-06-03 20:15:09.318+00	\N	f	f
\.


--
-- Data for Name: cart_line_item_adjustment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_line_item_adjustment (id, description, promotion_id, code, amount, raw_amount, provider_id, metadata, created_at, updated_at, deleted_at, item_id) FROM stdin;
\.


--
-- Data for Name: cart_line_item_tax_line; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_line_item_tax_line (id, description, tax_rate_id, code, rate, provider_id, metadata, created_at, updated_at, deleted_at, item_id) FROM stdin;
\.


--
-- Data for Name: cart_payment_collection; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_payment_collection (cart_id, payment_collection_id, id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: cart_promotion; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_promotion (cart_id, promotion_id, id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: cart_shipping_method; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_shipping_method (id, cart_id, name, description, amount, raw_amount, is_tax_inclusive, shipping_option_id, data, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: cart_shipping_method_adjustment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_shipping_method_adjustment (id, description, promotion_id, code, amount, raw_amount, provider_id, metadata, created_at, updated_at, deleted_at, shipping_method_id) FROM stdin;
\.


--
-- Data for Name: cart_shipping_method_tax_line; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cart_shipping_method_tax_line (id, description, tax_rate_id, code, rate, provider_id, metadata, created_at, updated_at, deleted_at, shipping_method_id) FROM stdin;
\.


--
-- Data for Name: credit_line; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.credit_line (id, cart_id, reference, reference_id, amount, raw_amount, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: currency; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.currency (code, symbol, symbol_native, decimal_digits, rounding, raw_rounding, name, created_at, updated_at, deleted_at) FROM stdin;
usd	$	$	2	0	{"value": "0", "precision": 20}	US Dollar	2025-06-03 14:58:25.779+00	2025-06-03 14:58:25.779+00	\N
cad	CA$	$	2	0	{"value": "0", "precision": 20}	Canadian Dollar	2025-06-03 14:58:25.78+00	2025-06-03 14:58:25.78+00	\N
eur	€	€	2	0	{"value": "0", "precision": 20}	Euro	2025-06-03 14:58:25.78+00	2025-06-03 14:58:25.78+00	\N
aed	AED	د.إ.‏	2	0	{"value": "0", "precision": 20}	United Arab Emirates Dirham	2025-06-03 14:58:25.78+00	2025-06-03 14:58:25.78+00	\N
afn	Af	؋	0	0	{"value": "0", "precision": 20}	Afghan Afghani	2025-06-03 14:58:25.78+00	2025-06-03 14:58:25.78+00	\N
all	ALL	Lek	0	0	{"value": "0", "precision": 20}	Albanian Lek	2025-06-03 14:58:25.78+00	2025-06-03 14:58:25.78+00	\N
amd	AMD	դր.	0	0	{"value": "0", "precision": 20}	Armenian Dram	2025-06-03 14:58:25.781+00	2025-06-03 14:58:25.781+00	\N
ars	AR$	$	2	0	{"value": "0", "precision": 20}	Argentine Peso	2025-06-03 14:58:25.781+00	2025-06-03 14:58:25.781+00	\N
aud	AU$	$	2	0	{"value": "0", "precision": 20}	Australian Dollar	2025-06-03 14:58:25.781+00	2025-06-03 14:58:25.781+00	\N
azn	man.	ман.	2	0	{"value": "0", "precision": 20}	Azerbaijani Manat	2025-06-03 14:58:25.781+00	2025-06-03 14:58:25.781+00	\N
bam	KM	KM	2	0	{"value": "0", "precision": 20}	Bosnia-Herzegovina Convertible Mark	2025-06-03 14:58:25.781+00	2025-06-03 14:58:25.781+00	\N
bdt	Tk	৳	2	0	{"value": "0", "precision": 20}	Bangladeshi Taka	2025-06-03 14:58:25.781+00	2025-06-03 14:58:25.781+00	\N
bgn	BGN	лв.	2	0	{"value": "0", "precision": 20}	Bulgarian Lev	2025-06-03 14:58:25.781+00	2025-06-03 14:58:25.781+00	\N
bhd	BD	د.ب.‏	3	0	{"value": "0", "precision": 20}	Bahraini Dinar	2025-06-03 14:58:25.781+00	2025-06-03 14:58:25.781+00	\N
bif	FBu	FBu	0	0	{"value": "0", "precision": 20}	Burundian Franc	2025-06-03 14:58:25.781+00	2025-06-03 14:58:25.781+00	\N
bnd	BN$	$	2	0	{"value": "0", "precision": 20}	Brunei Dollar	2025-06-03 14:58:25.781+00	2025-06-03 14:58:25.781+00	\N
bob	Bs	Bs	2	0	{"value": "0", "precision": 20}	Bolivian Boliviano	2025-06-03 14:58:25.781+00	2025-06-03 14:58:25.781+00	\N
brl	R$	R$	2	0	{"value": "0", "precision": 20}	Brazilian Real	2025-06-03 14:58:25.781+00	2025-06-03 14:58:25.781+00	\N
bwp	BWP	P	2	0	{"value": "0", "precision": 20}	Botswanan Pula	2025-06-03 14:58:25.782+00	2025-06-03 14:58:25.782+00	\N
byn	Br	руб.	2	0	{"value": "0", "precision": 20}	Belarusian Ruble	2025-06-03 14:58:25.782+00	2025-06-03 14:58:25.782+00	\N
bzd	BZ$	$	2	0	{"value": "0", "precision": 20}	Belize Dollar	2025-06-03 14:58:25.782+00	2025-06-03 14:58:25.782+00	\N
cdf	CDF	FrCD	2	0	{"value": "0", "precision": 20}	Congolese Franc	2025-06-03 14:58:25.782+00	2025-06-03 14:58:25.782+00	\N
chf	CHF	CHF	2	0.05	{"value": "0.05", "precision": 20}	Swiss Franc	2025-06-03 14:58:25.782+00	2025-06-03 14:58:25.782+00	\N
clp	CL$	$	0	0	{"value": "0", "precision": 20}	Chilean Peso	2025-06-03 14:58:25.782+00	2025-06-03 14:58:25.782+00	\N
cny	CN¥	CN¥	2	0	{"value": "0", "precision": 20}	Chinese Yuan	2025-06-03 14:58:25.782+00	2025-06-03 14:58:25.782+00	\N
cop	CO$	$	0	0	{"value": "0", "precision": 20}	Colombian Peso	2025-06-03 14:58:25.782+00	2025-06-03 14:58:25.782+00	\N
crc	₡	₡	0	0	{"value": "0", "precision": 20}	Costa Rican Colón	2025-06-03 14:58:25.782+00	2025-06-03 14:58:25.782+00	\N
cve	CV$	CV$	2	0	{"value": "0", "precision": 20}	Cape Verdean Escudo	2025-06-03 14:58:25.782+00	2025-06-03 14:58:25.782+00	\N
czk	Kč	Kč	2	0	{"value": "0", "precision": 20}	Czech Republic Koruna	2025-06-03 14:58:25.783+00	2025-06-03 14:58:25.783+00	\N
djf	Fdj	Fdj	0	0	{"value": "0", "precision": 20}	Djiboutian Franc	2025-06-03 14:58:25.783+00	2025-06-03 14:58:25.783+00	\N
dkk	Dkr	kr	2	0	{"value": "0", "precision": 20}	Danish Krone	2025-06-03 14:58:25.783+00	2025-06-03 14:58:25.783+00	\N
dop	RD$	RD$	2	0	{"value": "0", "precision": 20}	Dominican Peso	2025-06-03 14:58:25.783+00	2025-06-03 14:58:25.783+00	\N
dzd	DA	د.ج.‏	2	0	{"value": "0", "precision": 20}	Algerian Dinar	2025-06-03 14:58:25.783+00	2025-06-03 14:58:25.783+00	\N
eek	Ekr	kr	2	0	{"value": "0", "precision": 20}	Estonian Kroon	2025-06-03 14:58:25.783+00	2025-06-03 14:58:25.783+00	\N
egp	EGP	ج.م.‏	2	0	{"value": "0", "precision": 20}	Egyptian Pound	2025-06-03 14:58:25.783+00	2025-06-03 14:58:25.783+00	\N
ern	Nfk	Nfk	2	0	{"value": "0", "precision": 20}	Eritrean Nakfa	2025-06-03 14:58:25.783+00	2025-06-03 14:58:25.783+00	\N
etb	Br	Br	2	0	{"value": "0", "precision": 20}	Ethiopian Birr	2025-06-03 14:58:25.783+00	2025-06-03 14:58:25.783+00	\N
gbp	£	£	2	0	{"value": "0", "precision": 20}	British Pound Sterling	2025-06-03 14:58:25.783+00	2025-06-03 14:58:25.783+00	\N
gel	GEL	GEL	2	0	{"value": "0", "precision": 20}	Georgian Lari	2025-06-03 14:58:25.783+00	2025-06-03 14:58:25.783+00	\N
ghs	GH₵	GH₵	2	0	{"value": "0", "precision": 20}	Ghanaian Cedi	2025-06-03 14:58:25.783+00	2025-06-03 14:58:25.783+00	\N
gnf	FG	FG	0	0	{"value": "0", "precision": 20}	Guinean Franc	2025-06-03 14:58:25.783+00	2025-06-03 14:58:25.783+00	\N
gtq	GTQ	Q	2	0	{"value": "0", "precision": 20}	Guatemalan Quetzal	2025-06-03 14:58:25.783+00	2025-06-03 14:58:25.783+00	\N
hkd	HK$	$	2	0	{"value": "0", "precision": 20}	Hong Kong Dollar	2025-06-03 14:58:25.783+00	2025-06-03 14:58:25.783+00	\N
hnl	HNL	L	2	0	{"value": "0", "precision": 20}	Honduran Lempira	2025-06-03 14:58:25.784+00	2025-06-03 14:58:25.784+00	\N
hrk	kn	kn	2	0	{"value": "0", "precision": 20}	Croatian Kuna	2025-06-03 14:58:25.784+00	2025-06-03 14:58:25.784+00	\N
huf	Ft	Ft	0	0	{"value": "0", "precision": 20}	Hungarian Forint	2025-06-03 14:58:25.784+00	2025-06-03 14:58:25.784+00	\N
idr	Rp	Rp	0	0	{"value": "0", "precision": 20}	Indonesian Rupiah	2025-06-03 14:58:25.784+00	2025-06-03 14:58:25.784+00	\N
ils	₪	₪	2	0	{"value": "0", "precision": 20}	Israeli New Sheqel	2025-06-03 14:58:25.784+00	2025-06-03 14:58:25.784+00	\N
inr	Rs	₹	2	0	{"value": "0", "precision": 20}	Indian Rupee	2025-06-03 14:58:25.784+00	2025-06-03 14:58:25.784+00	\N
iqd	IQD	د.ع.‏	0	0	{"value": "0", "precision": 20}	Iraqi Dinar	2025-06-03 14:58:25.784+00	2025-06-03 14:58:25.784+00	\N
irr	IRR	﷼	0	0	{"value": "0", "precision": 20}	Iranian Rial	2025-06-03 14:58:25.784+00	2025-06-03 14:58:25.784+00	\N
isk	Ikr	kr	0	0	{"value": "0", "precision": 20}	Icelandic Króna	2025-06-03 14:58:25.784+00	2025-06-03 14:58:25.784+00	\N
jmd	J$	$	2	0	{"value": "0", "precision": 20}	Jamaican Dollar	2025-06-03 14:58:25.784+00	2025-06-03 14:58:25.784+00	\N
jod	JD	د.أ.‏	3	0	{"value": "0", "precision": 20}	Jordanian Dinar	2025-06-03 14:58:25.784+00	2025-06-03 14:58:25.784+00	\N
jpy	¥	￥	0	0	{"value": "0", "precision": 20}	Japanese Yen	2025-06-03 14:58:25.784+00	2025-06-03 14:58:25.784+00	\N
kes	Ksh	Ksh	2	0	{"value": "0", "precision": 20}	Kenyan Shilling	2025-06-03 14:58:25.784+00	2025-06-03 14:58:25.784+00	\N
khr	KHR	៛	2	0	{"value": "0", "precision": 20}	Cambodian Riel	2025-06-03 14:58:25.784+00	2025-06-03 14:58:25.784+00	\N
kmf	CF	FC	0	0	{"value": "0", "precision": 20}	Comorian Franc	2025-06-03 14:58:25.785+00	2025-06-03 14:58:25.785+00	\N
krw	₩	₩	0	0	{"value": "0", "precision": 20}	South Korean Won	2025-06-03 14:58:25.785+00	2025-06-03 14:58:25.785+00	\N
kwd	KD	د.ك.‏	3	0	{"value": "0", "precision": 20}	Kuwaiti Dinar	2025-06-03 14:58:25.785+00	2025-06-03 14:58:25.785+00	\N
kzt	KZT	тңг.	2	0	{"value": "0", "precision": 20}	Kazakhstani Tenge	2025-06-03 14:58:25.785+00	2025-06-03 14:58:25.785+00	\N
lbp	LB£	ل.ل.‏	0	0	{"value": "0", "precision": 20}	Lebanese Pound	2025-06-03 14:58:25.785+00	2025-06-03 14:58:25.785+00	\N
lkr	SLRs	SL Re	2	0	{"value": "0", "precision": 20}	Sri Lankan Rupee	2025-06-03 14:58:25.785+00	2025-06-03 14:58:25.785+00	\N
ltl	Lt	Lt	2	0	{"value": "0", "precision": 20}	Lithuanian Litas	2025-06-03 14:58:25.785+00	2025-06-03 14:58:25.785+00	\N
lvl	Ls	Ls	2	0	{"value": "0", "precision": 20}	Latvian Lats	2025-06-03 14:58:25.785+00	2025-06-03 14:58:25.785+00	\N
lyd	LD	د.ل.‏	3	0	{"value": "0", "precision": 20}	Libyan Dinar	2025-06-03 14:58:25.785+00	2025-06-03 14:58:25.785+00	\N
mad	MAD	د.م.‏	2	0	{"value": "0", "precision": 20}	Moroccan Dirham	2025-06-03 14:58:25.785+00	2025-06-03 14:58:25.785+00	\N
mdl	MDL	MDL	2	0	{"value": "0", "precision": 20}	Moldovan Leu	2025-06-03 14:58:25.785+00	2025-06-03 14:58:25.785+00	\N
mga	MGA	MGA	0	0	{"value": "0", "precision": 20}	Malagasy Ariary	2025-06-03 14:58:25.785+00	2025-06-03 14:58:25.785+00	\N
mkd	MKD	MKD	2	0	{"value": "0", "precision": 20}	Macedonian Denar	2025-06-03 14:58:25.785+00	2025-06-03 14:58:25.785+00	\N
mmk	MMK	K	0	0	{"value": "0", "precision": 20}	Myanma Kyat	2025-06-03 14:58:25.786+00	2025-06-03 14:58:25.786+00	\N
mnt	MNT	₮	0	0	{"value": "0", "precision": 20}	Mongolian Tugrig	2025-06-03 14:58:25.786+00	2025-06-03 14:58:25.786+00	\N
mop	MOP$	MOP$	2	0	{"value": "0", "precision": 20}	Macanese Pataca	2025-06-03 14:58:25.786+00	2025-06-03 14:58:25.786+00	\N
mur	MURs	MURs	0	0	{"value": "0", "precision": 20}	Mauritian Rupee	2025-06-03 14:58:25.786+00	2025-06-03 14:58:25.786+00	\N
mxn	MX$	$	2	0	{"value": "0", "precision": 20}	Mexican Peso	2025-06-03 14:58:25.786+00	2025-06-03 14:58:25.786+00	\N
myr	RM	RM	2	0	{"value": "0", "precision": 20}	Malaysian Ringgit	2025-06-03 14:58:25.786+00	2025-06-03 14:58:25.786+00	\N
mzn	MTn	MTn	2	0	{"value": "0", "precision": 20}	Mozambican Metical	2025-06-03 14:58:25.786+00	2025-06-03 14:58:25.786+00	\N
nad	N$	N$	2	0	{"value": "0", "precision": 20}	Namibian Dollar	2025-06-03 14:58:25.786+00	2025-06-03 14:58:25.786+00	\N
ngn	₦	₦	2	0	{"value": "0", "precision": 20}	Nigerian Naira	2025-06-03 14:58:25.786+00	2025-06-03 14:58:25.786+00	\N
nio	C$	C$	2	0	{"value": "0", "precision": 20}	Nicaraguan Córdoba	2025-06-03 14:58:25.786+00	2025-06-03 14:58:25.786+00	\N
nok	Nkr	kr	2	0	{"value": "0", "precision": 20}	Norwegian Krone	2025-06-03 14:58:25.786+00	2025-06-03 14:58:25.786+00	\N
npr	NPRs	नेरू	2	0	{"value": "0", "precision": 20}	Nepalese Rupee	2025-06-03 14:58:25.787+00	2025-06-03 14:58:25.787+00	\N
nzd	NZ$	$	2	0	{"value": "0", "precision": 20}	New Zealand Dollar	2025-06-03 14:58:25.787+00	2025-06-03 14:58:25.787+00	\N
omr	OMR	ر.ع.‏	3	0	{"value": "0", "precision": 20}	Omani Rial	2025-06-03 14:58:25.787+00	2025-06-03 14:58:25.787+00	\N
pab	B/.	B/.	2	0	{"value": "0", "precision": 20}	Panamanian Balboa	2025-06-03 14:58:25.787+00	2025-06-03 14:58:25.787+00	\N
pen	S/.	S/.	2	0	{"value": "0", "precision": 20}	Peruvian Nuevo Sol	2025-06-03 14:58:25.787+00	2025-06-03 14:58:25.787+00	\N
php	₱	₱	2	0	{"value": "0", "precision": 20}	Philippine Peso	2025-06-03 14:58:25.787+00	2025-06-03 14:58:25.787+00	\N
pkr	PKRs	₨	0	0	{"value": "0", "precision": 20}	Pakistani Rupee	2025-06-03 14:58:25.787+00	2025-06-03 14:58:25.787+00	\N
pln	zł	zł	2	0	{"value": "0", "precision": 20}	Polish Zloty	2025-06-03 14:58:25.787+00	2025-06-03 14:58:25.787+00	\N
pyg	₲	₲	0	0	{"value": "0", "precision": 20}	Paraguayan Guarani	2025-06-03 14:58:25.787+00	2025-06-03 14:58:25.787+00	\N
qar	QR	ر.ق.‏	2	0	{"value": "0", "precision": 20}	Qatari Rial	2025-06-03 14:58:25.787+00	2025-06-03 14:58:25.787+00	\N
ron	RON	RON	2	0	{"value": "0", "precision": 20}	Romanian Leu	2025-06-03 14:58:25.788+00	2025-06-03 14:58:25.788+00	\N
rsd	din.	дин.	0	0	{"value": "0", "precision": 20}	Serbian Dinar	2025-06-03 14:58:25.788+00	2025-06-03 14:58:25.788+00	\N
rub	RUB	₽.	2	0	{"value": "0", "precision": 20}	Russian Ruble	2025-06-03 14:58:25.788+00	2025-06-03 14:58:25.788+00	\N
rwf	RWF	FR	0	0	{"value": "0", "precision": 20}	Rwandan Franc	2025-06-03 14:58:25.788+00	2025-06-03 14:58:25.788+00	\N
sar	SR	ر.س.‏	2	0	{"value": "0", "precision": 20}	Saudi Riyal	2025-06-03 14:58:25.788+00	2025-06-03 14:58:25.788+00	\N
sdg	SDG	SDG	2	0	{"value": "0", "precision": 20}	Sudanese Pound	2025-06-03 14:58:25.788+00	2025-06-03 14:58:25.788+00	\N
sek	Skr	kr	2	0	{"value": "0", "precision": 20}	Swedish Krona	2025-06-03 14:58:25.788+00	2025-06-03 14:58:25.788+00	\N
sgd	S$	$	2	0	{"value": "0", "precision": 20}	Singapore Dollar	2025-06-03 14:58:25.788+00	2025-06-03 14:58:25.788+00	\N
sos	Ssh	Ssh	0	0	{"value": "0", "precision": 20}	Somali Shilling	2025-06-03 14:58:25.788+00	2025-06-03 14:58:25.788+00	\N
syp	SY£	ل.س.‏	0	0	{"value": "0", "precision": 20}	Syrian Pound	2025-06-03 14:58:25.788+00	2025-06-03 14:58:25.788+00	\N
thb	฿	฿	2	0	{"value": "0", "precision": 20}	Thai Baht	2025-06-03 14:58:25.789+00	2025-06-03 14:58:25.789+00	\N
tnd	DT	د.ت.‏	3	0	{"value": "0", "precision": 20}	Tunisian Dinar	2025-06-03 14:58:25.789+00	2025-06-03 14:58:25.789+00	\N
top	T$	T$	2	0	{"value": "0", "precision": 20}	Tongan Paʻanga	2025-06-03 14:58:25.789+00	2025-06-03 14:58:25.789+00	\N
try	₺	₺	2	0	{"value": "0", "precision": 20}	Turkish Lira	2025-06-03 14:58:25.789+00	2025-06-03 14:58:25.789+00	\N
ttd	TT$	$	2	0	{"value": "0", "precision": 20}	Trinidad and Tobago Dollar	2025-06-03 14:58:25.789+00	2025-06-03 14:58:25.789+00	\N
twd	NT$	NT$	2	0	{"value": "0", "precision": 20}	New Taiwan Dollar	2025-06-03 14:58:25.79+00	2025-06-03 14:58:25.79+00	\N
tzs	TSh	TSh	0	0	{"value": "0", "precision": 20}	Tanzanian Shilling	2025-06-03 14:58:25.79+00	2025-06-03 14:58:25.79+00	\N
uah	₴	₴	2	0	{"value": "0", "precision": 20}	Ukrainian Hryvnia	2025-06-03 14:58:25.79+00	2025-06-03 14:58:25.79+00	\N
ugx	USh	USh	0	0	{"value": "0", "precision": 20}	Ugandan Shilling	2025-06-03 14:58:25.79+00	2025-06-03 14:58:25.79+00	\N
uyu	$U	$	2	0	{"value": "0", "precision": 20}	Uruguayan Peso	2025-06-03 14:58:25.791+00	2025-06-03 14:58:25.791+00	\N
uzs	UZS	UZS	0	0	{"value": "0", "precision": 20}	Uzbekistan Som	2025-06-03 14:58:25.791+00	2025-06-03 14:58:25.791+00	\N
vef	Bs.F.	Bs.F.	2	0	{"value": "0", "precision": 20}	Venezuelan Bolívar	2025-06-03 14:58:25.791+00	2025-06-03 14:58:25.791+00	\N
vnd	₫	₫	0	0	{"value": "0", "precision": 20}	Vietnamese Dong	2025-06-03 14:58:25.791+00	2025-06-03 14:58:25.791+00	\N
xaf	FCFA	FCFA	0	0	{"value": "0", "precision": 20}	CFA Franc BEAC	2025-06-03 14:58:25.791+00	2025-06-03 14:58:25.791+00	\N
xof	CFA	CFA	0	0	{"value": "0", "precision": 20}	CFA Franc BCEAO	2025-06-03 14:58:25.792+00	2025-06-03 14:58:25.792+00	\N
yer	YR	ر.ي.‏	0	0	{"value": "0", "precision": 20}	Yemeni Rial	2025-06-03 14:58:25.792+00	2025-06-03 14:58:25.792+00	\N
zar	R	R	2	0	{"value": "0", "precision": 20}	South African Rand	2025-06-03 14:58:25.793+00	2025-06-03 14:58:25.793+00	\N
zmk	ZK	ZK	0	0	{"value": "0", "precision": 20}	Zambian Kwacha	2025-06-03 14:58:25.793+00	2025-06-03 14:58:25.793+00	\N
zwl	ZWL$	ZWL$	0	0	{"value": "0", "precision": 20}	Zimbabwean Dollar	2025-06-03 14:58:25.793+00	2025-06-03 14:58:25.793+00	\N
\.


--
-- Data for Name: customer; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customer (id, company_name, first_name, last_name, email, phone, has_account, metadata, created_at, updated_at, deleted_at, created_by) FROM stdin;
cus_01JWVJMGWCRQYD1EXDSCDWA5G0	\N	Carl	Stephen	carl@stephen.com	carl	t	\N	2025-06-03 19:00:06.157+00	2025-06-03 20:16:19.982+00	2025-06-03 20:16:19.98+00	\N
cus_01JWX6CTPJYMFNZED7CRDXDS2F	\N	Rahul	Awasti	rahul@awasti.com	\N	f	\N	2025-06-04 10:04:40.019+00	2025-06-04 10:05:52.997+00	2025-06-04 10:05:52.996+00	user_01JWV57Q1RWWV4BFY71HGCNCK6
cus_01JWX6GJCCYHFY953G0R84J9R4	\N	Rahul	Gowda	rahul@gowda.com		t	\N	2025-06-04 10:06:42.572+00	2025-06-04 10:06:42.572+00	\N	\N
\.


--
-- Data for Name: customer_account_holder; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customer_account_holder (customer_id, account_holder_id, id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: customer_address; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customer_address (id, customer_id, address_name, is_default_shipping, is_default_billing, company, first_name, last_name, address_1, address_2, city, country_code, province, postal_code, phone, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: customer_group; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customer_group (id, name, metadata, created_by, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: customer_group_customer; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.customer_group_customer (id, customer_id, customer_group_id, metadata, created_at, updated_at, created_by, deleted_at) FROM stdin;
\.


--
-- Data for Name: fulfillment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.fulfillment (id, location_id, packed_at, shipped_at, delivered_at, canceled_at, data, provider_id, shipping_option_id, metadata, delivery_address_id, created_at, updated_at, deleted_at, marked_shipped_by, created_by, requires_shipping) FROM stdin;
\.


--
-- Data for Name: fulfillment_address; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.fulfillment_address (id, company, first_name, last_name, address_1, address_2, city, country_code, province, postal_code, phone, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: fulfillment_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.fulfillment_item (id, title, sku, barcode, quantity, raw_quantity, line_item_id, inventory_item_id, fulfillment_id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: fulfillment_label; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.fulfillment_label (id, tracking_number, tracking_url, label_url, fulfillment_id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: fulfillment_provider; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.fulfillment_provider (id, is_enabled, created_at, updated_at, deleted_at) FROM stdin;
manual_manual	t	2025-06-03 14:58:27.112+00	2025-06-03 14:58:27.112+00	\N
\.


--
-- Data for Name: fulfillment_set; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.fulfillment_set (id, name, type, metadata, created_at, updated_at, deleted_at) FROM stdin;
fuset_01JWVMPHBE5DRM2NRJ69CSTBAY	Suvarnika Warehouse shipping	shipping	\N	2025-06-03 19:36:09.326+00	2025-06-03 19:36:43.637+00	2025-06-03 19:36:43.636+00
fuset_01JWVMPEH7TTRGFMEPWJY938QM	Suvarnika Warehouse pick up	pickup	\N	2025-06-03 19:36:06.44+00	2025-06-03 19:36:46.947+00	2025-06-03 19:36:46.947+00
fuset_01JWVMTJFN16Q9Y4CKRYJV926R	Suvarnika Warehouse shipping	shipping	\N	2025-06-03 19:38:21.557+00	2025-06-03 19:38:21.557+00	\N
fuset_01JWVMZPX01VYK7R5AKY56DEDN	Suvarnika Warehouse pick up	pickup	\N	2025-06-03 19:41:09.92+00	2025-06-03 19:41:09.92+00	\N
fuset_01JWV4TSA4EVE1EQTQ504WNK3E	European Warehouse delivery	shipping	\N	2025-06-03 14:58:51.333+00	2025-06-03 20:13:01.905+00	2025-06-03 20:13:01.903+00
fuset_01JWVPT5PMZPXBFZXY54T6M4E4	European Warehouse shipping	shipping	\N	2025-06-03 20:13:05.621+00	2025-06-03 20:13:11.93+00	2025-06-03 20:13:11.93+00
\.


--
-- Data for Name: geo_zone; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.geo_zone (id, type, country_code, province_code, city, service_zone_id, postal_expression, metadata, created_at, updated_at, deleted_at) FROM stdin;
fgz_01JWVMVTMNZP6VRYA5HS04Y5MT	country	in	\N	\N	serzo_01JWVMVTMNMEXQHRXQWBGPHDHG	\N	\N	2025-06-03 19:39:02.679+00	2025-06-03 19:39:02.679+00	\N
fgz_01JWVN170AEJXXZC4Y62NH4SFM	country	in	\N	\N	serzo_01JWVN170ADNFHAXT3PQYG9KVJ	\N	\N	2025-06-03 19:41:59.179+00	2025-06-03 19:41:59.179+00	\N
fgz_01JWV4TSA3XPP3QN76VS76HC8M	country	gb	\N	\N	serzo_01JWV4TSA4AF9R18NA65CNX73G	\N	\N	2025-06-03 14:58:51.333+00	2025-06-03 20:13:01.929+00	2025-06-03 20:13:01.903+00
fgz_01JWV4TSA3D48VGR9BYQ40T2CA	country	de	\N	\N	serzo_01JWV4TSA4AF9R18NA65CNX73G	\N	\N	2025-06-03 14:58:51.334+00	2025-06-03 20:13:01.929+00	2025-06-03 20:13:01.903+00
fgz_01JWV4TSA3NC96JGXCE3EWJ43Z	country	dk	\N	\N	serzo_01JWV4TSA4AF9R18NA65CNX73G	\N	\N	2025-06-03 14:58:51.334+00	2025-06-03 20:13:01.929+00	2025-06-03 20:13:01.903+00
fgz_01JWV4TSA33JE3BRK6TD068T51	country	se	\N	\N	serzo_01JWV4TSA4AF9R18NA65CNX73G	\N	\N	2025-06-03 14:58:51.334+00	2025-06-03 20:13:01.929+00	2025-06-03 20:13:01.903+00
fgz_01JWV4TSA3GYRPGDD1T8HRXG4A	country	fr	\N	\N	serzo_01JWV4TSA4AF9R18NA65CNX73G	\N	\N	2025-06-03 14:58:51.334+00	2025-06-03 20:13:01.929+00	2025-06-03 20:13:01.903+00
fgz_01JWV4TSA3AHB5JWYR2TTR2W3Z	country	es	\N	\N	serzo_01JWV4TSA4AF9R18NA65CNX73G	\N	\N	2025-06-03 14:58:51.334+00	2025-06-03 20:13:01.929+00	2025-06-03 20:13:01.903+00
fgz_01JWV4TSA3MJD65F8DD3DMA4JA	country	it	\N	\N	serzo_01JWV4TSA4AF9R18NA65CNX73G	\N	\N	2025-06-03 14:58:51.334+00	2025-06-03 20:13:01.929+00	2025-06-03 20:13:01.903+00
\.


--
-- Data for Name: image; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.image (id, url, metadata, created_at, updated_at, deleted_at, rank, product_id) FROM stdin;
img_01JWV4TSJTAR6129XZXY9HPB1G	https://medusa-public-images.s3.eu-west-1.amazonaws.com/tee-black-front.png	\N	2025-06-03 14:58:51.621+00	2025-06-03 14:58:51.621+00	\N	0	prod_01JWV4TSJNXGNTSQYWXRN0BS8Q
img_01JWV4TSJVSFG6KBJZJ2E67GZH	https://medusa-public-images.s3.eu-west-1.amazonaws.com/tee-black-back.png	\N	2025-06-03 14:58:51.621+00	2025-06-03 14:58:51.621+00	\N	1	prod_01JWV4TSJNXGNTSQYWXRN0BS8Q
img_01JWV4TSJV6RTPE7JFNSWS7SHK	https://medusa-public-images.s3.eu-west-1.amazonaws.com/tee-white-front.png	\N	2025-06-03 14:58:51.621+00	2025-06-03 14:58:51.621+00	\N	2	prod_01JWV4TSJNXGNTSQYWXRN0BS8Q
img_01JWV4TSJVN8PJ0RC2TYR83D6G	https://medusa-public-images.s3.eu-west-1.amazonaws.com/tee-white-back.png	\N	2025-06-03 14:58:51.621+00	2025-06-03 14:58:51.621+00	\N	3	prod_01JWV4TSJNXGNTSQYWXRN0BS8Q
img_01JWV4TSJXSW6B7A83A40X3B21	https://medusa-public-images.s3.eu-west-1.amazonaws.com/sweatshirt-vintage-front.png	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N	0	prod_01JWV4TSJNM0KAYDWEKD05E4YZ
img_01JWV4TSJX6VD5X0NEPJ6FCG0T	https://medusa-public-images.s3.eu-west-1.amazonaws.com/sweatshirt-vintage-back.png	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N	1	prod_01JWV4TSJNM0KAYDWEKD05E4YZ
img_01JWV4TSJZH0VT4QQ32XE12R91	https://medusa-public-images.s3.eu-west-1.amazonaws.com/sweatpants-gray-front.png	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N	0	prod_01JWV4TSJNKJ3H2G499Q2WSDK9
img_01JWV4TSJZAYG3AGQCY140V2B4	https://medusa-public-images.s3.eu-west-1.amazonaws.com/sweatpants-gray-back.png	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N	1	prod_01JWV4TSJNKJ3H2G499Q2WSDK9
img_01JWV4TSK0WPAT0N3FMERV3VEV	https://medusa-public-images.s3.eu-west-1.amazonaws.com/shorts-vintage-front.png	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N	0	prod_01JWV4TSJN1D77B7S37SCBA7YR
img_01JWV4TSK0DSVXD386WGRFAPP7	https://medusa-public-images.s3.eu-west-1.amazonaws.com/shorts-vintage-back.png	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N	1	prod_01JWV4TSJN1D77B7S37SCBA7YR
img_01JWVQWBFC7WXA52V5Y9WB9BVC	http://localhost:9000/static/1748982705574-Screenshot%202024-12-09%20132856.png	\N	2025-06-03 20:31:45.652+00	2025-06-04 12:19:27.489+00	2025-06-04 12:19:27.461+00	0	prod_01JWVQWBF8NKT9794TD62J7TDE
img_01JWXEMD9FEXE0VFSKXBCVW02G	http://localhost:9000/static/1749040116979-Screenshot%202024-10-26%20095905.png	\N	2025-06-04 12:28:37.041+00	2025-06-04 12:29:38.453+00	2025-06-04 12:29:38.443+00	0	prod_01JWXEMD9CR6P6P71VKJ62Q067
img_01JWXEMD9F7F4QCRYK4S07594R	http://localhost:9000/static/1749040116981-Screenshot%202024-10-26%20083241.png	\N	2025-06-04 12:28:37.042+00	2025-06-04 12:29:38.453+00	2025-06-04 12:29:38.443+00	1	prod_01JWXEMD9CR6P6P71VKJ62Q067
\.


--
-- Data for Name: inventory_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.inventory_item (id, created_at, updated_at, deleted_at, sku, origin_country, hs_code, mid_code, material, weight, length, height, width, requires_shipping, description, title, thumbnail, metadata) FROM stdin;
iitem_01JWV4TST43FSD0MYZA4WJS1D9	2025-06-03 14:58:51.854+00	2025-06-03 14:58:51.854+00	\N	SHIRT-S-BLACK	\N	\N	\N	\N	\N	\N	\N	\N	t	S / Black	S / Black	\N	\N
iitem_01JWV4TST4MJ7TA18Z86AMEK73	2025-06-03 14:58:51.854+00	2025-06-03 14:58:51.854+00	\N	SHIRT-S-WHITE	\N	\N	\N	\N	\N	\N	\N	\N	t	S / White	S / White	\N	\N
iitem_01JWV4TST56TP2ZWQDYW71XD2Q	2025-06-03 14:58:51.855+00	2025-06-03 14:58:51.855+00	\N	SHIRT-M-BLACK	\N	\N	\N	\N	\N	\N	\N	\N	t	M / Black	M / Black	\N	\N
iitem_01JWV4TST5TDRX9MV5QZQGYAXX	2025-06-03 14:58:51.855+00	2025-06-03 14:58:51.855+00	\N	SHIRT-M-WHITE	\N	\N	\N	\N	\N	\N	\N	\N	t	M / White	M / White	\N	\N
iitem_01JWV4TST5TEPWMM1KQC3MEQGE	2025-06-03 14:58:51.855+00	2025-06-03 14:58:51.855+00	\N	SHIRT-L-BLACK	\N	\N	\N	\N	\N	\N	\N	\N	t	L / Black	L / Black	\N	\N
iitem_01JWV4TST64TXRDFMH1A8QZP6G	2025-06-03 14:58:51.855+00	2025-06-03 14:58:51.855+00	\N	SHIRT-L-WHITE	\N	\N	\N	\N	\N	\N	\N	\N	t	L / White	L / White	\N	\N
iitem_01JWV4TST6BBQTBW4Y41NX1Q6T	2025-06-03 14:58:51.855+00	2025-06-03 14:58:51.855+00	\N	SHIRT-XL-BLACK	\N	\N	\N	\N	\N	\N	\N	\N	t	XL / Black	XL / Black	\N	\N
iitem_01JWV4TST6CEMNMXS8SZ2GRRBB	2025-06-03 14:58:51.855+00	2025-06-03 14:58:51.855+00	\N	SHIRT-XL-WHITE	\N	\N	\N	\N	\N	\N	\N	\N	t	XL / White	XL / White	\N	\N
iitem_01JWV4TST7CN4S4XVEPMND5XE3	2025-06-03 14:58:51.855+00	2025-06-03 14:58:51.855+00	\N	SWEATSHIRT-S	\N	\N	\N	\N	\N	\N	\N	\N	t	S	S	\N	\N
iitem_01JWV4TST7QN9GXS7RKE03EXV6	2025-06-03 14:58:51.855+00	2025-06-03 14:58:51.855+00	\N	SWEATSHIRT-M	\N	\N	\N	\N	\N	\N	\N	\N	t	M	M	\N	\N
iitem_01JWV4TST8GYSYNAY1Q5WN0943	2025-06-03 14:58:51.855+00	2025-06-03 14:58:51.855+00	\N	SWEATSHIRT-L	\N	\N	\N	\N	\N	\N	\N	\N	t	L	L	\N	\N
iitem_01JWV4TST82NJFWE5MHQAGFZ6B	2025-06-03 14:58:51.855+00	2025-06-03 14:58:51.855+00	\N	SWEATSHIRT-XL	\N	\N	\N	\N	\N	\N	\N	\N	t	XL	XL	\N	\N
iitem_01JWV4TST96QSEAR6M0Y2W28DH	2025-06-03 14:58:51.855+00	2025-06-03 14:58:51.855+00	\N	SWEATPANTS-S	\N	\N	\N	\N	\N	\N	\N	\N	t	S	S	\N	\N
iitem_01JWV4TST9H496JY2DD0MV9K3Z	2025-06-03 14:58:51.855+00	2025-06-03 14:58:51.855+00	\N	SWEATPANTS-M	\N	\N	\N	\N	\N	\N	\N	\N	t	M	M	\N	\N
iitem_01JWV4TST97GAW9HXCJW2ASQXT	2025-06-03 14:58:51.856+00	2025-06-03 14:58:51.856+00	\N	SWEATPANTS-L	\N	\N	\N	\N	\N	\N	\N	\N	t	L	L	\N	\N
iitem_01JWV4TSTAN15JE9Q28009YAPD	2025-06-03 14:58:51.856+00	2025-06-03 14:58:51.856+00	\N	SWEATPANTS-XL	\N	\N	\N	\N	\N	\N	\N	\N	t	XL	XL	\N	\N
iitem_01JWV4TSTA4T9FCEAYWE7GSQ4F	2025-06-03 14:58:51.856+00	2025-06-03 14:58:51.856+00	\N	SHORTS-S	\N	\N	\N	\N	\N	\N	\N	\N	t	S	S	\N	\N
iitem_01JWV4TSTAB56CTWMYAGJ81A90	2025-06-03 14:58:51.856+00	2025-06-03 14:58:51.856+00	\N	SHORTS-M	\N	\N	\N	\N	\N	\N	\N	\N	t	M	M	\N	\N
iitem_01JWV4TSTBMZ07TQN1G87TVMZ9	2025-06-03 14:58:51.856+00	2025-06-03 14:58:51.856+00	\N	SHORTS-L	\N	\N	\N	\N	\N	\N	\N	\N	t	L	L	\N	\N
iitem_01JWV4TSTBRD05H3ZZ76X9PE3X	2025-06-03 14:58:51.856+00	2025-06-03 14:58:51.856+00	\N	SHORTS-XL	\N	\N	\N	\N	\N	\N	\N	\N	t	XL	XL	\N	\N
iitem_01JWVQWBWPNV7BR1QY6ANNJXN9	2025-06-03 20:31:46.071+00	2025-06-04 12:19:27.366+00	2025-06-04 12:19:27.36+00	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	Saree Blue	Saree Blue	\N	\N
\.


--
-- Data for Name: inventory_level; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.inventory_level (id, created_at, updated_at, deleted_at, inventory_item_id, location_id, stocked_quantity, reserved_quantity, incoming_quantity, metadata, raw_stocked_quantity, raw_reserved_quantity, raw_incoming_quantity) FROM stdin;
ilev_01JWV4TT3F99VCWT553SJDH3XW	2025-06-03 14:58:52.148+00	2025-06-03 14:58:52.148+00	\N	iitem_01JWV4TST43FSD0MYZA4WJS1D9	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3FSCR3WYGNG4J2C69M	2025-06-03 14:58:52.148+00	2025-06-03 14:58:52.148+00	\N	iitem_01JWV4TST4MJ7TA18Z86AMEK73	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3GCG3CP8TEJS00DYA3	2025-06-03 14:58:52.148+00	2025-06-03 14:58:52.148+00	\N	iitem_01JWV4TST56TP2ZWQDYW71XD2Q	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3GP36Z1W9XEVG2PXR3	2025-06-03 14:58:52.149+00	2025-06-03 14:58:52.149+00	\N	iitem_01JWV4TST5TDRX9MV5QZQGYAXX	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3GZ90F28AH86B8T418	2025-06-03 14:58:52.149+00	2025-06-03 14:58:52.149+00	\N	iitem_01JWV4TST5TEPWMM1KQC3MEQGE	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3GH42YQ41JD29EFQFE	2025-06-03 14:58:52.149+00	2025-06-03 14:58:52.149+00	\N	iitem_01JWV4TST64TXRDFMH1A8QZP6G	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3HR0AF7RMEMKXCE9CF	2025-06-03 14:58:52.149+00	2025-06-03 14:58:52.149+00	\N	iitem_01JWV4TST6BBQTBW4Y41NX1Q6T	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3HTGCMP94HPAZD67MZ	2025-06-03 14:58:52.149+00	2025-06-03 14:58:52.149+00	\N	iitem_01JWV4TST6CEMNMXS8SZ2GRRBB	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3HACDYWT7EPWHM20Y4	2025-06-03 14:58:52.149+00	2025-06-03 14:58:52.149+00	\N	iitem_01JWV4TST7CN4S4XVEPMND5XE3	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3HBH6A36E88TB4B2WB	2025-06-03 14:58:52.149+00	2025-06-03 14:58:52.149+00	\N	iitem_01JWV4TST7QN9GXS7RKE03EXV6	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3JFD33FY530MTA7NPE	2025-06-03 14:58:52.149+00	2025-06-03 14:58:52.149+00	\N	iitem_01JWV4TST82NJFWE5MHQAGFZ6B	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3JPHGRM2KRV9JZQB2X	2025-06-03 14:58:52.149+00	2025-06-03 14:58:52.149+00	\N	iitem_01JWV4TST8GYSYNAY1Q5WN0943	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3JFVV25659Z2ZYHWYC	2025-06-03 14:58:52.149+00	2025-06-03 14:58:52.149+00	\N	iitem_01JWV4TST96QSEAR6M0Y2W28DH	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3J3K65A7VX7WY6RJSK	2025-06-03 14:58:52.149+00	2025-06-03 14:58:52.149+00	\N	iitem_01JWV4TST97GAW9HXCJW2ASQXT	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3K8GS6WBRXY894KX2R	2025-06-03 14:58:52.149+00	2025-06-03 14:58:52.149+00	\N	iitem_01JWV4TST9H496JY2DD0MV9K3Z	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3KWRV19KDV12MNQ6X9	2025-06-03 14:58:52.149+00	2025-06-03 14:58:52.149+00	\N	iitem_01JWV4TSTA4T9FCEAYWE7GSQ4F	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3KCZ7AWDMBSB1RWP82	2025-06-03 14:58:52.149+00	2025-06-03 14:58:52.149+00	\N	iitem_01JWV4TSTAB56CTWMYAGJ81A90	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3K10Y328SXGWFQPMS2	2025-06-03 14:58:52.149+00	2025-06-03 14:58:52.149+00	\N	iitem_01JWV4TSTAN15JE9Q28009YAPD	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3KS8EEGRG2RMTGS6WJ	2025-06-03 14:58:52.149+00	2025-06-03 14:58:52.149+00	\N	iitem_01JWV4TSTBMZ07TQN1G87TVMZ9	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWV4TT3KFHHATWY54YB9TAA2	2025-06-03 14:58:52.149+00	2025-06-03 14:58:52.149+00	\N	iitem_01JWV4TSTBRD05H3ZZ76X9PE3X	sloc_01JWV4TS8Z0YGJJXBRBS066025	1000000	0	0	\N	{"value": "1000000", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWVNZZZW3W6TH86XK8BVS3QV	2025-06-03 19:58:47.805+00	2025-06-03 19:58:47.805+00	\N	iitem_01JWV4TST43FSD0MYZA4WJS1D9	sloc_01JWVMP9KWJVHVQF0MTF41P220	50	0	0	\N	{"value": "50", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWVNZZZWCXPBWVD2F47W442S	2025-06-03 19:58:47.807+00	2025-06-03 19:58:47.807+00	\N	iitem_01JWV4TST4MJ7TA18Z86AMEK73	sloc_01JWVMP9KWJVHVQF0MTF41P220	50	0	0	\N	{"value": "50", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWVP0QYZS1YF8S3KS91YVQ0X	2025-06-03 19:59:12.352+00	2025-06-03 19:59:26.765+00	\N	iitem_01JWV4TSTAN15JE9Q28009YAPD	sloc_01JWVMP9KWJVHVQF0MTF41P220	200	0	0	\N	{"value": "200", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWVPKS3BGSR24VMSQRYY4XZT	2025-06-03 20:09:36.113+00	2025-06-03 20:09:36.113+00	\N	iitem_01JWV4TSTA4T9FCEAYWE7GSQ4F	sloc_01JWVMP9KWJVHVQF0MTF41P220	200	0	0	\N	{"value": "200", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWVPKS3C71T7W3TJSXFYBPTB	2025-06-03 20:09:36.113+00	2025-06-03 20:09:36.113+00	\N	iitem_01JWV4TSTAB56CTWMYAGJ81A90	sloc_01JWVMP9KWJVHVQF0MTF41P220	200	0	0	\N	{"value": "200", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWVPKS3D8CD13JYHMA10907M	2025-06-03 20:09:36.113+00	2025-06-03 20:09:36.113+00	\N	iitem_01JWV4TSTBMZ07TQN1G87TVMZ9	sloc_01JWVMP9KWJVHVQF0MTF41P220	150	0	0	\N	{"value": "150", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWVPKS3FJMMHWYSRZ3220ZVN	2025-06-03 20:09:36.113+00	2025-06-03 20:09:36.113+00	\N	iitem_01JWV4TSTBRD05H3ZZ76X9PE3X	sloc_01JWVMP9KWJVHVQF0MTF41P220	200	0	0	\N	{"value": "200", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
ilev_01JWVQX3RGJ3HS7XBP8KVDPQM7	2025-06-03 20:32:10.512+00	2025-06-04 12:19:27.415+00	2025-06-04 12:19:27.36+00	iitem_01JWVQWBWPNV7BR1QY6ANNJXN9	sloc_01JWVMP9KWJVHVQF0MTF41P220	700	0	0	\N	{"value": "700", "precision": 20}	{"value": "0", "precision": 20}	{"value": "0", "precision": 20}
\.


--
-- Data for Name: invite; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.invite (id, email, accepted, token, expires_at, metadata, created_at, updated_at, deleted_at) FROM stdin;
invite_01JWV4TGMD2A0M7J23DPC0XKK2	admin@medusa-test.com	f	eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6Imludml0ZV8wMUpXVjRUR01EMkEwTTdKMjNEUEMwWEtLMiIsImVtYWlsIjoiYWRtaW5AbWVkdXNhLXRlc3QuY29tIiwiaWF0IjoxNzQ4OTYyNzIyLCJleHAiOjE3NDkwNDkxMjIsImp0aSI6IjEwNWE0ZmYwLTY0ZjctNGMyYS1hNDc2LWVmNDVkMjkyODk2MCJ9.1fIdE5SwDqBysB2CRu0_NJDpYD6z1TzH-Uo5QsT3fcQ	2025-06-04 14:58:42.445+00	\N	2025-06-03 14:58:42.449+00	2025-06-03 15:05:55.024+00	2025-06-03 15:05:55.023+00
\.


--
-- Data for Name: link_module_migrations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.link_module_migrations (id, table_name, link_descriptor, created_at) FROM stdin;
1	cart_payment_collection	{"toModel": "payment_collection", "toModule": "payment", "fromModel": "cart", "fromModule": "cart"}	2025-06-03 14:58:16.438269
2	cart_promotion	{"toModel": "promotions", "toModule": "promotion", "fromModel": "cart", "fromModule": "cart"}	2025-06-03 14:58:16.458725
3	location_fulfillment_provider	{"toModel": "fulfillment_provider", "toModule": "fulfillment", "fromModel": "location", "fromModule": "stock_location"}	2025-06-03 14:58:16.463545
4	location_fulfillment_set	{"toModel": "fulfillment_set", "toModule": "fulfillment", "fromModel": "location", "fromModule": "stock_location"}	2025-06-03 14:58:16.47337
5	order_fulfillment	{"toModel": "fulfillments", "toModule": "fulfillment", "fromModel": "order", "fromModule": "order"}	2025-06-03 14:58:16.476663
6	order_cart	{"toModel": "cart", "toModule": "cart", "fromModel": "order", "fromModule": "order"}	2025-06-03 14:58:16.475098
7	order_payment_collection	{"toModel": "payment_collection", "toModule": "payment", "fromModel": "order", "fromModule": "order"}	2025-06-03 14:58:16.479789
8	return_fulfillment	{"toModel": "fulfillments", "toModule": "fulfillment", "fromModel": "return", "fromModule": "order"}	2025-06-03 14:58:16.494518
9	order_promotion	{"toModel": "promotion", "toModule": "promotion", "fromModel": "order", "fromModule": "order"}	2025-06-03 14:58:16.494212
10	product_sales_channel	{"toModel": "sales_channel", "toModule": "sales_channel", "fromModel": "product", "fromModule": "product"}	2025-06-03 14:58:16.50323
11	product_variant_inventory_item	{"toModel": "inventory", "toModule": "inventory", "fromModel": "variant", "fromModule": "product"}	2025-06-03 14:58:16.506641
12	product_variant_price_set	{"toModel": "price_set", "toModule": "pricing", "fromModel": "variant", "fromModule": "product"}	2025-06-03 14:58:16.510054
13	publishable_api_key_sales_channel	{"toModel": "sales_channel", "toModule": "sales_channel", "fromModel": "api_key", "fromModule": "api_key"}	2025-06-03 14:58:16.511335
14	region_payment_provider	{"toModel": "payment_provider", "toModule": "payment", "fromModel": "region", "fromModule": "region"}	2025-06-03 14:58:16.512073
15	sales_channel_stock_location	{"toModel": "location", "toModule": "stock_location", "fromModel": "sales_channel", "fromModule": "sales_channel"}	2025-06-03 14:58:16.515003
16	shipping_option_price_set	{"toModel": "price_set", "toModule": "pricing", "fromModel": "shipping_option", "fromModule": "fulfillment"}	2025-06-03 14:58:16.519896
17	product_shipping_profile	{"toModel": "shipping_profile", "toModule": "fulfillment", "fromModel": "product", "fromModule": "product"}	2025-06-03 14:58:16.520406
18	customer_account_holder	{"toModel": "account_holder", "toModule": "payment", "fromModel": "customer", "fromModule": "customer"}	2025-06-03 14:58:16.523119
\.


--
-- Data for Name: location_fulfillment_provider; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.location_fulfillment_provider (stock_location_id, fulfillment_provider_id, id, created_at, updated_at, deleted_at) FROM stdin;
sloc_01JWVMP9KWJVHVQF0MTF41P220	manual_manual	locfp_01JWVN3BQZER1WBGK6E3PY4012	2025-06-03 19:43:09.873665+00	2025-06-03 19:43:09.873665+00	\N
sloc_01JWV4TS8Z0YGJJXBRBS066025	manual_manual	locfp_01JWV4TS9GP9VBM6C016VHCHD6	2025-06-03 14:58:51.312429+00	2025-06-03 20:13:40.455+00	2025-06-03 20:13:40.454+00
\.


--
-- Data for Name: location_fulfillment_set; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.location_fulfillment_set (stock_location_id, fulfillment_set_id, id, created_at, updated_at, deleted_at) FROM stdin;
sloc_01JWVMP9KWJVHVQF0MTF41P220	fuset_01JWVMPHBE5DRM2NRJ69CSTBAY	locfs_01JWVMPHCQV1BPT0VB8PBRBVCX	2025-06-03 19:36:09.411395+00	2025-06-03 19:36:43.678+00	2025-06-03 19:36:43.677+00
sloc_01JWVMP9KWJVHVQF0MTF41P220	fuset_01JWVMPEH7TTRGFMEPWJY938QM	locfs_01JWVMPEHVEGSJSCS0QPFM0CX7	2025-06-03 19:36:06.442826+00	2025-06-03 19:36:46.995+00	2025-06-03 19:36:46.994+00
sloc_01JWVMP9KWJVHVQF0MTF41P220	fuset_01JWVMTJFN16Q9Y4CKRYJV926R	locfs_01JWVMTJGW7BX9J0V2FYV40RJZ	2025-06-03 19:38:21.828987+00	2025-06-03 19:38:21.828987+00	\N
sloc_01JWVMP9KWJVHVQF0MTF41P220	fuset_01JWVMZPX01VYK7R5AKY56DEDN	locfs_01JWVMZPXWTVNZ6G4E176FG10Z	2025-06-03 19:41:09.960743+00	2025-06-03 19:41:09.960743+00	\N
sloc_01JWV4TS8Z0YGJJXBRBS066025	fuset_01JWV4TSA4EVE1EQTQ504WNK3E	locfs_01JWV4TSB0J9Z7V73AMB2W2NAE	2025-06-03 14:58:51.359947+00	2025-06-03 20:13:01.97+00	2025-06-03 20:13:01.969+00
sloc_01JWV4TS8Z0YGJJXBRBS066025	fuset_01JWVPT5PMZPXBFZXY54T6M4E4	locfs_01JWVPT5QW3R7Y0PWJYY03QS5J	2025-06-03 20:13:05.601726+00	2025-06-03 20:13:11.948+00	2025-06-03 20:13:11.948+00
\.


--
-- Data for Name: mikro_orm_migrations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mikro_orm_migrations (id, name, executed_at) FROM stdin;
1	Migration20240307161216	2025-06-03 14:58:09.390283+00
2	Migration20241210073813	2025-06-03 14:58:09.390283+00
3	Migration20250106142624	2025-06-03 14:58:09.390283+00
4	Migration20250120110820	2025-06-03 14:58:09.390283+00
5	Migration20240307132720	2025-06-03 14:58:09.671989+00
6	Migration20240719123015	2025-06-03 14:58:09.671989+00
7	Migration20241213063611	2025-06-03 14:58:09.671989+00
8	InitialSetup20240401153642	2025-06-03 14:58:09.944309+00
9	Migration20240601111544	2025-06-03 14:58:09.944309+00
10	Migration202408271511	2025-06-03 14:58:09.944309+00
11	Migration20241122120331	2025-06-03 14:58:09.944309+00
12	Migration20241125090957	2025-06-03 14:58:09.944309+00
13	Migration20250411073236	2025-06-03 14:58:09.944309+00
14	Migration20250516081326	2025-06-03 14:58:09.944309+00
15	Migration20230929122253	2025-06-03 14:58:10.48472+00
16	Migration20240322094407	2025-06-03 14:58:10.48472+00
17	Migration20240322113359	2025-06-03 14:58:10.48472+00
18	Migration20240322120125	2025-06-03 14:58:10.48472+00
19	Migration20240626133555	2025-06-03 14:58:10.48472+00
20	Migration20240704094505	2025-06-03 14:58:10.48472+00
21	Migration20241127114534	2025-06-03 14:58:10.48472+00
22	Migration20241127223829	2025-06-03 14:58:10.48472+00
23	Migration20241128055359	2025-06-03 14:58:10.48472+00
24	Migration20241212190401	2025-06-03 14:58:10.48472+00
25	Migration20250408145122	2025-06-03 14:58:10.48472+00
26	Migration20250409122219	2025-06-03 14:58:10.48472+00
27	Migration20240227120221	2025-06-03 14:58:10.932103+00
28	Migration20240617102917	2025-06-03 14:58:10.932103+00
29	Migration20240624153824	2025-06-03 14:58:10.932103+00
30	Migration20241211061114	2025-06-03 14:58:10.932103+00
31	Migration20250113094144	2025-06-03 14:58:10.932103+00
32	Migration20250120110700	2025-06-03 14:58:10.932103+00
33	Migration20250226130616	2025-06-03 14:58:10.932103+00
34	Migration20240124154000	2025-06-03 14:58:11.246982+00
35	Migration20240524123112	2025-06-03 14:58:11.246982+00
36	Migration20240602110946	2025-06-03 14:58:11.246982+00
37	Migration20241211074630	2025-06-03 14:58:11.246982+00
38	Migration20240115152146	2025-06-03 14:58:11.412999+00
39	Migration20240222170223	2025-06-03 14:58:11.495069+00
40	Migration20240831125857	2025-06-03 14:58:11.495069+00
41	Migration20241106085918	2025-06-03 14:58:11.495069+00
42	Migration20241205095237	2025-06-03 14:58:11.495069+00
43	Migration20241216183049	2025-06-03 14:58:11.495069+00
44	Migration20241218091938	2025-06-03 14:58:11.495069+00
45	Migration20250120115059	2025-06-03 14:58:11.495069+00
46	Migration20250212131240	2025-06-03 14:58:11.495069+00
47	Migration20250326151602	2025-06-03 14:58:11.495069+00
48	Migration20240205173216	2025-06-03 14:58:11.724956+00
49	Migration20240624200006	2025-06-03 14:58:11.724956+00
50	Migration20250120110744	2025-06-03 14:58:11.724956+00
51	InitialSetup20240221144943	2025-06-03 14:58:11.865987+00
52	Migration20240604080145	2025-06-03 14:58:11.865987+00
53	Migration20241205122700	2025-06-03 14:58:11.865987+00
54	InitialSetup20240227075933	2025-06-03 14:58:11.95482+00
55	Migration20240621145944	2025-06-03 14:58:11.95482+00
56	Migration20241206083313	2025-06-03 14:58:11.95482+00
57	Migration20240227090331	2025-06-03 14:58:12.054096+00
58	Migration20240710135844	2025-06-03 14:58:12.054096+00
59	Migration20240924114005	2025-06-03 14:58:12.054096+00
60	Migration20241212052837	2025-06-03 14:58:12.054096+00
61	InitialSetup20240228133303	2025-06-03 14:58:12.205361+00
62	Migration20240624082354	2025-06-03 14:58:12.205361+00
63	Migration20240225134525	2025-06-03 14:58:12.270289+00
64	Migration20240806072619	2025-06-03 14:58:12.270289+00
65	Migration20241211151053	2025-06-03 14:58:12.270289+00
66	Migration20250115160517	2025-06-03 14:58:12.270289+00
67	Migration20250120110552	2025-06-03 14:58:12.270289+00
68	Migration20250123122334	2025-06-03 14:58:12.270289+00
69	Migration20250206105639	2025-06-03 14:58:12.270289+00
70	Migration20250207132723	2025-06-03 14:58:12.270289+00
71	Migration20240219102530	2025-06-03 14:58:12.483627+00
72	Migration20240604100512	2025-06-03 14:58:12.483627+00
73	Migration20240715102100	2025-06-03 14:58:12.483627+00
74	Migration20240715174100	2025-06-03 14:58:12.483627+00
75	Migration20240716081800	2025-06-03 14:58:12.483627+00
76	Migration20240801085921	2025-06-03 14:58:12.483627+00
77	Migration20240821164505	2025-06-03 14:58:12.483627+00
78	Migration20240821170920	2025-06-03 14:58:12.483627+00
79	Migration20240827133639	2025-06-03 14:58:12.483627+00
80	Migration20240902195921	2025-06-03 14:58:12.483627+00
81	Migration20240913092514	2025-06-03 14:58:12.483627+00
82	Migration20240930122627	2025-06-03 14:58:12.483627+00
83	Migration20241014142943	2025-06-03 14:58:12.483627+00
84	Migration20241106085223	2025-06-03 14:58:12.483627+00
85	Migration20241129124827	2025-06-03 14:58:12.483627+00
86	Migration20241217162224	2025-06-03 14:58:12.483627+00
87	Migration20250326151554	2025-06-03 14:58:12.483627+00
88	Migration20240205025928	2025-06-03 14:58:13.116835+00
89	Migration20240529080336	2025-06-03 14:58:13.116835+00
90	Migration20241202100304	2025-06-03 14:58:13.116835+00
91	Migration20240214033943	2025-06-03 14:58:13.499552+00
92	Migration20240703095850	2025-06-03 14:58:13.499552+00
93	Migration20241202103352	2025-06-03 14:58:13.499552+00
94	Migration20240311145700_InitialSetupMigration	2025-06-03 14:58:13.688032+00
95	Migration20240821170957	2025-06-03 14:58:13.688032+00
96	Migration20240917161003	2025-06-03 14:58:13.688032+00
97	Migration20241217110416	2025-06-03 14:58:13.688032+00
98	Migration20250113122235	2025-06-03 14:58:13.688032+00
99	Migration20250120115002	2025-06-03 14:58:13.688032+00
100	Migration20240509083918_InitialSetupMigration	2025-06-03 14:58:14.345851+00
101	Migration20240628075401	2025-06-03 14:58:14.345851+00
102	Migration20240830094712	2025-06-03 14:58:14.345851+00
103	Migration20250120110514	2025-06-03 14:58:14.345851+00
104	Migration20231228143900	2025-06-03 14:58:14.900824+00
105	Migration20241206101446	2025-06-03 14:58:14.900824+00
106	Migration20250128174331	2025-06-03 14:58:14.900824+00
107	Migration20250505092459	2025-06-03 14:58:14.900824+00
\.


--
-- Data for Name: notification; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.notification (id, "to", channel, template, data, trigger_type, resource_id, resource_type, receiver_id, original_notification_id, idempotency_key, external_id, provider_id, created_at, updated_at, deleted_at, status) FROM stdin;
\.


--
-- Data for Name: notification_provider; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.notification_provider (id, handle, name, is_enabled, channels, created_at, updated_at, deleted_at) FROM stdin;
local	local	local	t	{feed}	2025-06-03 14:58:27.237+00	2025-06-03 14:58:27.237+00	\N
\.


--
-- Data for Name: order; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."order" (id, region_id, display_id, customer_id, version, sales_channel_id, status, is_draft_order, email, currency_code, shipping_address_id, billing_address_id, no_notification, metadata, created_at, updated_at, deleted_at, canceled_at) FROM stdin;
\.


--
-- Data for Name: order_address; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_address (id, customer_id, company, first_name, last_name, address_1, address_2, city, country_code, province, postal_code, phone, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_cart; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_cart (order_id, cart_id, id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_change; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_change (id, order_id, version, description, status, internal_note, created_by, requested_by, requested_at, confirmed_by, confirmed_at, declined_by, declined_reason, metadata, declined_at, canceled_by, canceled_at, created_at, updated_at, change_type, deleted_at, return_id, claim_id, exchange_id) FROM stdin;
\.


--
-- Data for Name: order_change_action; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_change_action (id, order_id, version, ordering, order_change_id, reference, reference_id, action, details, amount, raw_amount, internal_note, applied, created_at, updated_at, deleted_at, return_id, claim_id, exchange_id) FROM stdin;
\.


--
-- Data for Name: order_claim; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_claim (id, order_id, return_id, order_version, display_id, type, no_notification, refund_amount, raw_refund_amount, metadata, created_at, updated_at, deleted_at, canceled_at, created_by) FROM stdin;
\.


--
-- Data for Name: order_claim_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_claim_item (id, claim_id, item_id, is_additional_item, reason, quantity, raw_quantity, note, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_claim_item_image; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_claim_item_image (id, claim_item_id, url, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_credit_line; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_credit_line (id, order_id, reference, reference_id, amount, raw_amount, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_exchange; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_exchange (id, order_id, return_id, order_version, display_id, no_notification, allow_backorder, difference_due, raw_difference_due, metadata, created_at, updated_at, deleted_at, canceled_at, created_by) FROM stdin;
\.


--
-- Data for Name: order_exchange_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_exchange_item (id, exchange_id, item_id, quantity, raw_quantity, note, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_fulfillment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_fulfillment (order_id, fulfillment_id, id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_item (id, order_id, version, item_id, quantity, raw_quantity, fulfilled_quantity, raw_fulfilled_quantity, shipped_quantity, raw_shipped_quantity, return_requested_quantity, raw_return_requested_quantity, return_received_quantity, raw_return_received_quantity, return_dismissed_quantity, raw_return_dismissed_quantity, written_off_quantity, raw_written_off_quantity, metadata, created_at, updated_at, deleted_at, delivered_quantity, raw_delivered_quantity, unit_price, raw_unit_price, compare_at_unit_price, raw_compare_at_unit_price) FROM stdin;
\.


--
-- Data for Name: order_line_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_line_item (id, totals_id, title, subtitle, thumbnail, variant_id, product_id, product_title, product_description, product_subtitle, product_type, product_collection, product_handle, variant_sku, variant_barcode, variant_title, variant_option_values, requires_shipping, is_discountable, is_tax_inclusive, compare_at_unit_price, raw_compare_at_unit_price, unit_price, raw_unit_price, metadata, created_at, updated_at, deleted_at, is_custom_price, product_type_id, is_giftcard) FROM stdin;
\.


--
-- Data for Name: order_line_item_adjustment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_line_item_adjustment (id, description, promotion_id, code, amount, raw_amount, provider_id, created_at, updated_at, item_id, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_line_item_tax_line; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_line_item_tax_line (id, description, tax_rate_id, code, rate, raw_rate, provider_id, created_at, updated_at, item_id, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_payment_collection; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_payment_collection (order_id, payment_collection_id, id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_promotion; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_promotion (order_id, promotion_id, id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_shipping; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_shipping (id, order_id, version, shipping_method_id, created_at, updated_at, deleted_at, return_id, claim_id, exchange_id) FROM stdin;
\.


--
-- Data for Name: order_shipping_method; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_shipping_method (id, name, description, amount, raw_amount, is_tax_inclusive, shipping_option_id, data, metadata, created_at, updated_at, deleted_at, is_custom_amount) FROM stdin;
\.


--
-- Data for Name: order_shipping_method_adjustment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_shipping_method_adjustment (id, description, promotion_id, code, amount, raw_amount, provider_id, created_at, updated_at, shipping_method_id, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_shipping_method_tax_line; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_shipping_method_tax_line (id, description, tax_rate_id, code, rate, raw_rate, provider_id, created_at, updated_at, shipping_method_id, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_summary; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_summary (id, order_id, version, totals, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: order_transaction; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_transaction (id, order_id, version, amount, raw_amount, currency_code, reference, reference_id, created_at, updated_at, deleted_at, return_id, claim_id, exchange_id) FROM stdin;
\.


--
-- Data for Name: payment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.payment (id, amount, raw_amount, currency_code, provider_id, data, created_at, updated_at, deleted_at, captured_at, canceled_at, payment_collection_id, payment_session_id, metadata) FROM stdin;
\.


--
-- Data for Name: payment_collection; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.payment_collection (id, currency_code, amount, raw_amount, authorized_amount, raw_authorized_amount, captured_amount, raw_captured_amount, refunded_amount, raw_refunded_amount, created_at, updated_at, deleted_at, completed_at, status, metadata) FROM stdin;
\.


--
-- Data for Name: payment_collection_payment_providers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.payment_collection_payment_providers (payment_collection_id, payment_provider_id) FROM stdin;
\.


--
-- Data for Name: payment_provider; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.payment_provider (id, is_enabled, created_at, updated_at, deleted_at) FROM stdin;
pp_system_default	t	2025-06-03 14:58:26.176+00	2025-06-03 14:58:26.176+00	\N
\.


--
-- Data for Name: payment_session; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.payment_session (id, currency_code, amount, raw_amount, provider_id, data, context, status, authorized_at, payment_collection_id, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: price; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.price (id, title, price_set_id, currency_code, raw_amount, rules_count, created_at, updated_at, deleted_at, price_list_id, amount, min_quantity, max_quantity) FROM stdin;
price_01JWV4TSDZYVGD37M7JYVJ0VD6	\N	pset_01JWV4TSE0YMGN2A04TDE4V9HG	usd	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.458+00	2025-06-03 14:58:51.458+00	\N	\N	10	\N	\N
price_01JWV4TSDZXK35M3QQVQ8VPHYV	\N	pset_01JWV4TSE0YMGN2A04TDE4V9HG	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.458+00	2025-06-03 14:58:51.458+00	\N	\N	10	\N	\N
price_01JWV4TSE0DQFZNTPB36GJFG7C	\N	pset_01JWV4TSE0YMGN2A04TDE4V9HG	eur	{"value": "10", "precision": 20}	1	2025-06-03 14:58:51.458+00	2025-06-03 14:58:51.458+00	\N	\N	10	\N	\N
price_01JWV4TSE1DV4K14X63SENQV2S	\N	pset_01JWV4TSE1FTAJEQQCS29GREHP	usd	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.459+00	2025-06-03 14:58:51.459+00	\N	\N	10	\N	\N
price_01JWV4TSE10E2C51Z8MYDRBXAC	\N	pset_01JWV4TSE1FTAJEQQCS29GREHP	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.459+00	2025-06-03 14:58:51.459+00	\N	\N	10	\N	\N
price_01JWV4TSE13FAHWYMNQPFJJV9S	\N	pset_01JWV4TSE1FTAJEQQCS29GREHP	eur	{"value": "10", "precision": 20}	1	2025-06-03 14:58:51.459+00	2025-06-03 14:58:51.459+00	\N	\N	10	\N	\N
price_01JWV4TSX8TKTW22R9C1V87F8X	\N	pset_01JWV4TSX8YRSF0TCN79RRV8B7	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	10	\N	\N
price_01JWV4TSX8M4CWPF375A7DPK4X	\N	pset_01JWV4TSX8YRSF0TCN79RRV8B7	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	15	\N	\N
price_01JWV4TSX91F81TV9DP5Y1X6E2	\N	pset_01JWV4TSX9QGYY40SS0TH8ZG52	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	10	\N	\N
price_01JWV4TSX9WQ9TQVTWHPEJKZ52	\N	pset_01JWV4TSX9QGYY40SS0TH8ZG52	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	15	\N	\N
price_01JWV4TSXAFY0NKM5TBVC6CP2Q	\N	pset_01JWV4TSXA35SYS5QRQDPZ0EF7	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	10	\N	\N
price_01JWV4TSXAT2JHRTNAQW7FA13M	\N	pset_01JWV4TSXA35SYS5QRQDPZ0EF7	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	15	\N	\N
price_01JWV4TSXB1SVF2RPQD0XWZ470	\N	pset_01JWV4TSXBNY3BG3Z275W8YAJ0	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	10	\N	\N
price_01JWV4TSXBNMBDR3MB9J2GC89G	\N	pset_01JWV4TSXBNY3BG3Z275W8YAJ0	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	15	\N	\N
price_01JWV4TSXC8Y6MWH1EF7BNMNSK	\N	pset_01JWV4TSXC4KVGSQDCR30TM0JE	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	10	\N	\N
price_01JWV4TSXCXJE6AKGXA44KXR0J	\N	pset_01JWV4TSXC4KVGSQDCR30TM0JE	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	15	\N	\N
price_01JWV4TSXDH48QQZY5KX41KE7X	\N	pset_01JWV4TSXDAQ2G92SESRCN4VQF	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	10	\N	\N
price_01JWV4TSXDTD06XM3BF1978WX3	\N	pset_01JWV4TSXDAQ2G92SESRCN4VQF	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	15	\N	\N
price_01JWV4TSXDRW41VB7FKCFX8E0D	\N	pset_01JWV4TSXES02Y4FPA23X67WB3	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	10	\N	\N
price_01JWV4TSXESTDD12P29CCY1AP8	\N	pset_01JWV4TSXES02Y4FPA23X67WB3	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	15	\N	\N
price_01JWV4TSXEQ5293Y2BFEKVFW3P	\N	pset_01JWV4TSXFAKHBVZ9YXPTXXA6Z	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	10	\N	\N
price_01JWV4TSXF9X245Y3AVMGP9DNX	\N	pset_01JWV4TSXFAKHBVZ9YXPTXXA6Z	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	15	\N	\N
price_01JWV4TSXF4CSKW7TFC2KV19YB	\N	pset_01JWV4TSXH47SHDS2THKNSA0ZM	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	10	\N	\N
price_01JWV4TSXH3QFQQAC5RQ9CQYXH	\N	pset_01JWV4TSXH47SHDS2THKNSA0ZM	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	15	\N	\N
price_01JWV4TSXHCT609DN1XQ1J0784	\N	pset_01JWV4TSXJJTC9GK9KQ384VGGQ	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	10	\N	\N
price_01JWV4TSXJP8K3XVZNAHA9R2ZW	\N	pset_01JWV4TSXJJTC9GK9KQ384VGGQ	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	15	\N	\N
price_01JWV4TSXKVGV8GD3A4X084CXA	\N	pset_01JWV4TSXKQGRAM3N0WAJGCAA6	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.962+00	2025-06-03 14:58:51.962+00	\N	\N	10	\N	\N
price_01JWV4TSXK7VGJZPH5N5W5DXRN	\N	pset_01JWV4TSXKQGRAM3N0WAJGCAA6	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.962+00	2025-06-03 14:58:51.962+00	\N	\N	15	\N	\N
price_01JWV4TSXKGVZG3RYD51ZJPB0W	\N	pset_01JWV4TSXMJ1FBPJNMKHX2HZPH	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.962+00	2025-06-03 14:58:51.962+00	\N	\N	10	\N	\N
price_01JWV4TSXM95CDPM255NM9DVY5	\N	pset_01JWV4TSXMJ1FBPJNMKHX2HZPH	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.962+00	2025-06-03 14:58:51.962+00	\N	\N	15	\N	\N
price_01JWV4TSXM8NDM4VBWJXWPBFH5	\N	pset_01JWV4TSXMYG4XTXCW2XBJ97HP	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.962+00	2025-06-03 14:58:51.962+00	\N	\N	10	\N	\N
price_01JWV4TSXMNEWAT366DFW37GND	\N	pset_01JWV4TSXMYG4XTXCW2XBJ97HP	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.962+00	2025-06-03 14:58:51.962+00	\N	\N	15	\N	\N
price_01JWV4TSXMBXVT2N35E6VKDE0C	\N	pset_01JWV4TSXN62ZEZVQYN0TY343Y	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.962+00	2025-06-03 14:58:51.962+00	\N	\N	10	\N	\N
price_01JWV4TSXNF7FE8KVJ827T5N7K	\N	pset_01JWV4TSXN62ZEZVQYN0TY343Y	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.962+00	2025-06-03 14:58:51.962+00	\N	\N	15	\N	\N
price_01JWV4TSXN4N7NW34KH45NYNQQ	\N	pset_01JWV4TSXNQF2JD9X62FYABV1M	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.962+00	2025-06-03 14:58:51.962+00	\N	\N	10	\N	\N
price_01JWV4TSXNQ4WQN8DMVG0SWHPF	\N	pset_01JWV4TSXNQF2JD9X62FYABV1M	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.962+00	2025-06-03 14:58:51.962+00	\N	\N	15	\N	\N
price_01JWV4TSXN8D2WKHPNCFFSY7CD	\N	pset_01JWV4TSXP0DTP8KCQY6PJSCBH	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.962+00	2025-06-03 14:58:51.962+00	\N	\N	10	\N	\N
price_01JWV4TSXPF1S21A16E1PDZ6RJ	\N	pset_01JWV4TSXP0DTP8KCQY6PJSCBH	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.962+00	2025-06-03 14:58:51.962+00	\N	\N	15	\N	\N
price_01JWV4TSXPT1X8W65CPPJX9PDP	\N	pset_01JWV4TSXPQRY314H7W8HFVNXB	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.962+00	2025-06-03 14:58:51.962+00	\N	\N	10	\N	\N
price_01JWV4TSXPXEQG43F0VREVTN47	\N	pset_01JWV4TSXPQRY314H7W8HFVNXB	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.962+00	2025-06-03 14:58:51.962+00	\N	\N	15	\N	\N
price_01JWV4TSXQH2GQJKZBNB8A0ZT7	\N	pset_01JWV4TSXQCB71DDGXW6TJWQ84	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.962+00	2025-06-03 14:58:51.962+00	\N	\N	10	\N	\N
price_01JWV4TSXQHSCKPN7T6D2323JV	\N	pset_01JWV4TSXQCB71DDGXW6TJWQ84	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.962+00	2025-06-03 14:58:51.962+00	\N	\N	15	\N	\N
price_01JWVN8XH9J6QYZ51G7JXG89WX	\N	pset_01JWVN8XHBJT827ZHBFNGNV927	inr	{"value": "50", "precision": 20}	0	2025-06-03 19:46:11.629+00	2025-06-03 19:46:11.629+00	\N	\N	50	\N	\N
price_01JWVN8XHBTESE6RQ3TN0EKQPH	\N	pset_01JWVN8XHBJT827ZHBFNGNV927	inr	{"value": "50", "precision": 20}	1	2025-06-03 19:46:11.63+00	2025-06-03 19:46:11.63+00	\N	\N	50	\N	\N
price_01JWVN9SHAA389V5PAE0ERE9F5	\N	pset_01JWVN9SHB89R7F0CCF69X40YG	inr	{"value": "60", "precision": 20}	0	2025-06-03 19:46:40.299+00	2025-06-03 19:46:40.299+00	\N	\N	60	\N	\N
price_01JWVN9SHBZXPW5YSC4JQ8HVQN	\N	pset_01JWVN9SHB89R7F0CCF69X40YG	inr	{"value": "60", "precision": 20}	1	2025-06-03 19:46:40.299+00	2025-06-03 19:46:40.299+00	\N	\N	60	\N	\N
price_01JWVNAM84X525H620WTW18YZZ	\N	pset_01JWVNAM85QFKXRF5F9CF4Z85Y	inr	{"value": "0", "precision": 20}	0	2025-06-03 19:47:07.654+00	2025-06-03 19:47:07.654+00	\N	\N	0	\N	\N
price_01JWVNAM85C0Q35TYM29YQ7V1W	\N	pset_01JWVNAM85QFKXRF5F9CF4Z85Y	inr	{"value": "0", "precision": 20}	1	2025-06-03 19:47:07.654+00	2025-06-03 19:47:07.654+00	\N	\N	0	\N	\N
price_01JWV4TSX6S6GNPVGC5DEMT3B8	\N	pset_01JWV4TSX6QX2Y0ZM9F1GJJYS2	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	10	\N	\N
price_01JWV4TSX6MRDWNJMY5TW5CMJE	\N	pset_01JWV4TSX6QX2Y0ZM9F1GJJYS2	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	15	\N	\N
price_01JWVQ52DQP0W4KYPX9KPB3NYJ	\N	pset_01JWV4TSX6QX2Y0ZM9F1GJJYS2	inr	{"value": "550", "precision": 20}	0	2025-06-03 20:19:02.638474+00	2025-06-03 20:19:02.638474+00	\N	\N	550	\N	\N
price_01JWVQ52DS37223FJAAT876SMY	\N	pset_01JWV4TSX6QX2Y0ZM9F1GJJYS2	inr	{"value": "550", "precision": 20}	1	2025-06-03 20:19:02.638474+00	2025-06-03 20:19:02.638474+00	\N	\N	550	\N	\N
price_01JWV4TSX7CHNK7BT5N6H9JDV9	\N	pset_01JWV4TSX7EY80CHQ02K1KCFK9	eur	{"value": "10", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	10	\N	\N
price_01JWV4TSX77W1XY55HGG7CEJN3	\N	pset_01JWV4TSX7EY80CHQ02K1KCFK9	usd	{"value": "15", "precision": 20}	0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N	\N	15	\N	\N
price_01JWVQ6R5NP2E1JKCQJ2Z007R9	\N	pset_01JWV4TSX7EY80CHQ02K1KCFK9	inr	{"value": "350", "precision": 20}	0	2025-06-03 20:19:57.894032+00	2025-06-03 20:19:57.894032+00	\N	\N	350	\N	\N
price_01JWVQ6R5N55MJ0ET2523ZKS1D	\N	pset_01JWV4TSX7EY80CHQ02K1KCFK9	inr	{"value": "350", "precision": 20}	1	2025-06-03 20:19:57.894032+00	2025-06-03 20:19:57.894032+00	\N	\N	350	\N	\N
price_01JWVQWC48Q9JFGBE2SWG3F9G7	\N	pset_01JWVQWC4HW3JY9D5HF7PNPK4C	inr	{"value": "1000", "precision": 20}	0	2025-06-03 20:31:46.325+00	2025-06-04 12:19:27.515+00	2025-06-04 12:19:27.496+00	\N	1000	\N	\N
price_01JWVQWC4HNSYACJZX2XD825BN	\N	pset_01JWVQWC4HW3JY9D5HF7PNPK4C	inr	{"value": "1000", "precision": 20}	1	2025-06-03 20:31:46.326+00	2025-06-04 12:19:27.515+00	2025-06-04 12:19:27.496+00	\N	1000	\N	\N
price_01JWXEMDSB5K308YZ4HGCWD06X	\N	pset_01JWXEMDSCEKKKKQWP8SNEQ9QT	inr	{"value": "650", "precision": 20}	0	2025-06-04 12:28:37.551+00	2025-06-04 12:29:38.485+00	2025-06-04 12:29:38.478+00	\N	650	\N	\N
price_01JWXEMDSCGV6VPJHG6G9AW5MZ	\N	pset_01JWXEMDSCEKKKKQWP8SNEQ9QT	inr	{"value": "650", "precision": 20}	1	2025-06-04 12:28:37.551+00	2025-06-04 12:29:38.485+00	2025-06-04 12:29:38.478+00	\N	650	\N	\N
\.


--
-- Data for Name: price_list; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.price_list (id, status, starts_at, ends_at, rules_count, title, description, type, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: price_list_rule; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.price_list_rule (id, price_list_id, created_at, updated_at, deleted_at, value, attribute) FROM stdin;
\.


--
-- Data for Name: price_preference; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.price_preference (id, attribute, value, is_tax_inclusive, created_at, updated_at, deleted_at) FROM stdin;
prpref_01JWV4TGJWXAFGRNSKFZVTKYHB	currency_code	eur	f	2025-06-03 14:58:42.397+00	2025-06-03 14:58:42.397+00	\N
prpref_01JWV4TS5APMYWPQ41BH3PS8NA	currency_code	usd	f	2025-06-03 14:58:51.179+00	2025-06-03 14:58:51.179+00	\N
prpref_01JWV4TS7CDCWTAB24G98B5SFE	region_id	reg_01JWV4TS6156VBKQ8GPVZ8ZH5M	f	2025-06-03 14:58:51.245+00	2025-06-03 14:58:51.245+00	\N
prpref_01JWVM3F5CND0EANVJA96ETRMW	currency_code	inr	f	2025-06-03 19:25:44.492+00	2025-06-03 19:25:44.492+00	\N
prpref_01JWVM9M8BC5V1KE60ZJJ3MXW7	region_id	reg_01JWVM9M78A5HRX4X16T42PNW3	f	2025-06-03 19:29:06.315+00	2025-06-03 19:29:06.315+00	\N
\.


--
-- Data for Name: price_rule; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.price_rule (id, value, priority, price_id, created_at, updated_at, deleted_at, attribute, operator) FROM stdin;
prule_01JWV4TSE0VKAWJE767PT97Z4Q	reg_01JWV4TS6156VBKQ8GPVZ8ZH5M	0	price_01JWV4TSE0DQFZNTPB36GJFG7C	2025-06-03 14:58:51.458+00	2025-06-03 14:58:51.458+00	\N	region_id	eq
prule_01JWV4TSE1FB4N7NJWXJ7827JW	reg_01JWV4TS6156VBKQ8GPVZ8ZH5M	0	price_01JWV4TSE13FAHWYMNQPFJJV9S	2025-06-03 14:58:51.459+00	2025-06-03 14:58:51.459+00	\N	region_id	eq
prule_01JWVN8XHATQPBQ62EWQDPRCMM	reg_01JWVM9M78A5HRX4X16T42PNW3	0	price_01JWVN8XHBTESE6RQ3TN0EKQPH	2025-06-03 19:46:11.63+00	2025-06-03 19:46:11.63+00	\N	region_id	eq
prule_01JWVN9SHBFT4EFJBZKHZ62H14	reg_01JWVM9M78A5HRX4X16T42PNW3	0	price_01JWVN9SHBZXPW5YSC4JQ8HVQN	2025-06-03 19:46:40.299+00	2025-06-03 19:46:40.299+00	\N	region_id	eq
prule_01JWVNAM854GPD51Y8B425CJ50	reg_01JWVM9M78A5HRX4X16T42PNW3	0	price_01JWVNAM85C0Q35TYM29YQ7V1W	2025-06-03 19:47:07.654+00	2025-06-03 19:47:07.654+00	\N	region_id	eq
prule_01JWVQ52EGJGE2JZG6BB8X6QNC	reg_01JWVM9M78A5HRX4X16T42PNW3	0	price_01JWVQ52DS37223FJAAT876SMY	2025-06-03 20:19:02.638474+00	2025-06-03 20:19:02.638474+00	\N	region_id	eq
prule_01JWVQ6R629EEDS97F6Z2RA291	reg_01JWVM9M78A5HRX4X16T42PNW3	0	price_01JWVQ6R5N55MJ0ET2523ZKS1D	2025-06-03 20:19:57.894032+00	2025-06-03 20:19:57.894032+00	\N	region_id	eq
prule_01JWVQWC4FFETBCM7M0AFVNPFX	reg_01JWVM9M78A5HRX4X16T42PNW3	0	price_01JWVQWC4HNSYACJZX2XD825BN	2025-06-03 20:31:46.326+00	2025-06-04 12:19:27.535+00	2025-06-04 12:19:27.496+00	region_id	eq
prule_01JWXEMDSB0Z94ZTHM7C5AC0KW	reg_01JWVM9M78A5HRX4X16T42PNW3	0	price_01JWXEMDSCGV6VPJHG6G9AW5MZ	2025-06-04 12:28:37.552+00	2025-06-04 12:29:38.494+00	2025-06-04 12:29:38.478+00	region_id	eq
\.


--
-- Data for Name: price_set; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.price_set (id, created_at, updated_at, deleted_at) FROM stdin;
pset_01JWV4TSE0YMGN2A04TDE4V9HG	2025-06-03 14:58:51.458+00	2025-06-03 14:58:51.458+00	\N
pset_01JWV4TSE1FTAJEQQCS29GREHP	2025-06-03 14:58:51.458+00	2025-06-03 14:58:51.458+00	\N
pset_01JWV4TSX8YRSF0TCN79RRV8B7	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N
pset_01JWV4TSX9QGYY40SS0TH8ZG52	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N
pset_01JWV4TSXA35SYS5QRQDPZ0EF7	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N
pset_01JWV4TSXBNY3BG3Z275W8YAJ0	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N
pset_01JWV4TSXC4KVGSQDCR30TM0JE	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N
pset_01JWV4TSXDAQ2G92SESRCN4VQF	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N
pset_01JWV4TSXES02Y4FPA23X67WB3	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N
pset_01JWV4TSXFAKHBVZ9YXPTXXA6Z	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N
pset_01JWV4TSXH47SHDS2THKNSA0ZM	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N
pset_01JWV4TSXJJTC9GK9KQ384VGGQ	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N
pset_01JWV4TSXKQGRAM3N0WAJGCAA6	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N
pset_01JWV4TSXMJ1FBPJNMKHX2HZPH	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N
pset_01JWV4TSXMYG4XTXCW2XBJ97HP	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N
pset_01JWV4TSXN62ZEZVQYN0TY343Y	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N
pset_01JWV4TSXNQF2JD9X62FYABV1M	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N
pset_01JWV4TSXP0DTP8KCQY6PJSCBH	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N
pset_01JWV4TSXPQRY314H7W8HFVNXB	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N
pset_01JWV4TSXQCB71DDGXW6TJWQ84	2025-06-03 14:58:51.961+00	2025-06-03 14:58:51.961+00	\N
pset_01JWVN8XHBJT827ZHBFNGNV927	2025-06-03 19:46:11.628+00	2025-06-03 19:46:11.628+00	\N
pset_01JWVN9SHB89R7F0CCF69X40YG	2025-06-03 19:46:40.299+00	2025-06-03 19:46:40.299+00	\N
pset_01JWVNAM85QFKXRF5F9CF4Z85Y	2025-06-03 19:47:07.654+00	2025-06-03 19:47:07.654+00	\N
pset_01JWV4TSX6QX2Y0ZM9F1GJJYS2	2025-06-03 14:58:51.96+00	2025-06-03 14:58:51.96+00	\N
pset_01JWV4TSX7EY80CHQ02K1KCFK9	2025-06-03 14:58:51.96+00	2025-06-03 14:58:51.96+00	\N
pset_01JWVQWC4HW3JY9D5HF7PNPK4C	2025-06-03 20:31:46.323+00	2025-06-04 12:19:27.497+00	2025-06-04 12:19:27.496+00
pset_01JWXEMDSCEKKKKQWP8SNEQ9QT	2025-06-04 12:28:37.55+00	2025-06-04 12:29:38.479+00	2025-06-04 12:29:38.478+00
\.


--
-- Data for Name: product; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product (id, title, handle, subtitle, description, is_giftcard, status, thumbnail, weight, length, height, width, origin_country, hs_code, mid_code, material, collection_id, type_id, discountable, external_id, created_at, updated_at, deleted_at, metadata) FROM stdin;
prod_01JWV4TSJNXGNTSQYWXRN0BS8Q	Medusa T-Shirt	t-shirt	\N	Reimagine the feeling of a classic T-shirt. With our cotton T-shirts, everyday essentials no longer have to be ordinary.	f	published	https://medusa-public-images.s3.eu-west-1.amazonaws.com/tee-black-front.png	400	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	\N	2025-06-03 14:58:51.618+00	2025-06-03 14:58:51.618+00	\N	\N
prod_01JWV4TSJNM0KAYDWEKD05E4YZ	Medusa Sweatshirt	sweatshirt	\N	Reimagine the feeling of a classic sweatshirt. With our cotton sweatshirt, everyday essentials no longer have to be ordinary.	f	published	https://medusa-public-images.s3.eu-west-1.amazonaws.com/sweatshirt-vintage-front.png	400	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	\N	2025-06-03 14:58:51.618+00	2025-06-03 14:58:51.619+00	\N	\N
prod_01JWV4TSJNKJ3H2G499Q2WSDK9	Medusa Sweatpants	sweatpants	\N	Reimagine the feeling of classic sweatpants. With our cotton sweatpants, everyday essentials no longer have to be ordinary.	f	published	https://medusa-public-images.s3.eu-west-1.amazonaws.com/sweatpants-gray-front.png	400	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	\N	2025-06-03 14:58:51.619+00	2025-06-03 14:58:51.619+00	\N	\N
prod_01JWV4TSJN1D77B7S37SCBA7YR	Medusa Shorts	shorts	\N	Reimagine the feeling of classic shorts. With our cotton shorts, everyday essentials no longer have to be ordinary.	f	published	https://medusa-public-images.s3.eu-west-1.amazonaws.com/shorts-vintage-front.png	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	\N	2025-06-03 14:58:51.619+00	2025-06-03 20:10:55.549+00	\N	\N
prod_01JWVQWBF8NKT9794TD62J7TDE	Saree	saree	Warm and cosy	Lengthy saree	f	published	http://localhost:9000/static/1748982705574-Screenshot%202024-12-09%20132856.png	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	\N	2025-06-03 20:31:45.65+00	2025-06-04 12:19:27.463+00	2025-06-04 12:19:27.461+00	\N
prod_01JWXEMD9CR6P6P71VKJ62Q067	Formal Shirt	formal	Formal and business	A formal and business ready shirt. Entirely cotton material.	f	published	http://localhost:9000/static/1749040116979-Screenshot%202024-10-26%20095905.png	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	t	\N	2025-06-04 12:28:37.041+00	2025-06-04 12:29:38.443+00	2025-06-04 12:29:38.443+00	\N
\.


--
-- Data for Name: product_category; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_category (id, name, description, handle, mpath, is_active, is_internal, rank, parent_category_id, created_at, updated_at, deleted_at, metadata) FROM stdin;
pcat_01JWV4TSHSAXM2Q5G0J28SBSVZ	Shirts		shirts	pcat_01JWV4TSHSAXM2Q5G0J28SBSVZ	t	f	0	\N	2025-06-03 14:58:51.581+00	2025-06-03 14:58:51.581+00	\N	\N
pcat_01JWV4TSHT3J461BYT56VHJMZ5	Sweatshirts		sweatshirts	pcat_01JWV4TSHT3J461BYT56VHJMZ5	t	f	1	\N	2025-06-03 14:58:51.582+00	2025-06-03 14:58:51.582+00	\N	\N
pcat_01JWV4TSHWQ1GV15H19F6Z5PSW	Pants		pants	pcat_01JWV4TSHWQ1GV15H19F6Z5PSW	t	f	2	\N	2025-06-03 14:58:51.582+00	2025-06-03 14:58:51.582+00	\N	\N
pcat_01JWV4TSHX60X0Z4ADTC2N1RVR	Merch		merch	pcat_01JWV4TSHX60X0Z4ADTC2N1RVR	t	f	3	\N	2025-06-03 14:58:51.582+00	2025-06-03 14:58:51.582+00	\N	\N
\.


--
-- Data for Name: product_category_product; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_category_product (product_id, product_category_id) FROM stdin;
prod_01JWV4TSJNXGNTSQYWXRN0BS8Q	pcat_01JWV4TSHSAXM2Q5G0J28SBSVZ
prod_01JWV4TSJNM0KAYDWEKD05E4YZ	pcat_01JWV4TSHT3J461BYT56VHJMZ5
prod_01JWV4TSJNKJ3H2G499Q2WSDK9	pcat_01JWV4TSHWQ1GV15H19F6Z5PSW
prod_01JWV4TSJN1D77B7S37SCBA7YR	pcat_01JWV4TSHX60X0Z4ADTC2N1RVR
prod_01JWVQWBF8NKT9794TD62J7TDE	pcat_01JWV4TSHSAXM2Q5G0J28SBSVZ
\.


--
-- Data for Name: product_collection; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_collection (id, title, handle, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: product_option; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_option (id, title, product_id, metadata, created_at, updated_at, deleted_at) FROM stdin;
opt_01JWV4TSJSR4DY66W31Z3R0RQC	Size	prod_01JWV4TSJNXGNTSQYWXRN0BS8Q	\N	2025-06-03 14:58:51.619+00	2025-06-03 14:58:51.619+00	\N
opt_01JWV4TSJT4ZY1GWPTB3C62QBA	Color	prod_01JWV4TSJNXGNTSQYWXRN0BS8Q	\N	2025-06-03 14:58:51.621+00	2025-06-03 14:58:51.621+00	\N
opt_01JWV4TSJXARWBC810ZZGJZKF6	Size	prod_01JWV4TSJNM0KAYDWEKD05E4YZ	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N
opt_01JWV4TSJY0CQNRNP2KGZQX12K	Size	prod_01JWV4TSJNKJ3H2G499Q2WSDK9	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N
opt_01JWV4TSK0G17XWSX0E9YYA3EJ	Size	prod_01JWV4TSJN1D77B7S37SCBA7YR	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N
opt_01JWVQWBFBZGDMQKB5F81MW19Q	Default option	prod_01JWVQWBF8NKT9794TD62J7TDE	\N	2025-06-03 20:31:45.652+00	2025-06-04 12:19:27.489+00	2025-06-04 12:19:27.461+00
opt_01JWXEMD9EWB2E6W7QP3HAZMGT	Default option	prod_01JWXEMD9CR6P6P71VKJ62Q067	\N	2025-06-04 12:28:37.041+00	2025-06-04 12:29:38.453+00	2025-06-04 12:29:38.443+00
\.


--
-- Data for Name: product_option_value; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_option_value (id, value, option_id, metadata, created_at, updated_at, deleted_at) FROM stdin;
optval_01JWV4TSJRQVCEZ7J791F1G2EJ	S	opt_01JWV4TSJSR4DY66W31Z3R0RQC	\N	2025-06-03 14:58:51.621+00	2025-06-03 14:58:51.621+00	\N
optval_01JWV4TSJSS7ZZXMMRXF99W8G3	M	opt_01JWV4TSJSR4DY66W31Z3R0RQC	\N	2025-06-03 14:58:51.621+00	2025-06-03 14:58:51.621+00	\N
optval_01JWV4TSJSJ9YTDASCBD0GN8X1	L	opt_01JWV4TSJSR4DY66W31Z3R0RQC	\N	2025-06-03 14:58:51.621+00	2025-06-03 14:58:51.621+00	\N
optval_01JWV4TSJS1A27SKKQY3P19CK9	XL	opt_01JWV4TSJSR4DY66W31Z3R0RQC	\N	2025-06-03 14:58:51.621+00	2025-06-03 14:58:51.621+00	\N
optval_01JWV4TSJSMEBYTDPH1J2YC1R6	Black	opt_01JWV4TSJT4ZY1GWPTB3C62QBA	\N	2025-06-03 14:58:51.621+00	2025-06-03 14:58:51.621+00	\N
optval_01JWV4TSJTN4CAE18D934HZ09Q	White	opt_01JWV4TSJT4ZY1GWPTB3C62QBA	\N	2025-06-03 14:58:51.621+00	2025-06-03 14:58:51.621+00	\N
optval_01JWV4TSJW8E2W99TG387N0R5B	S	opt_01JWV4TSJXARWBC810ZZGJZKF6	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N
optval_01JWV4TSJWWAN82P3GJPESMH4F	M	opt_01JWV4TSJXARWBC810ZZGJZKF6	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N
optval_01JWV4TSJXNWM5ZS1M1X8YE0QM	L	opt_01JWV4TSJXARWBC810ZZGJZKF6	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N
optval_01JWV4TSJX0BDA3Z0Q77PAQ5PY	XL	opt_01JWV4TSJXARWBC810ZZGJZKF6	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N
optval_01JWV4TSJYV4TZEWQNEZDR9G5G	S	opt_01JWV4TSJY0CQNRNP2KGZQX12K	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N
optval_01JWV4TSJY17HT1WPTQ0XFEPDP	M	opt_01JWV4TSJY0CQNRNP2KGZQX12K	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N
optval_01JWV4TSJYN3Z4KN3D85RCCH0M	L	opt_01JWV4TSJY0CQNRNP2KGZQX12K	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N
optval_01JWV4TSJYCZPBCSYEKWNMREMQ	XL	opt_01JWV4TSJY0CQNRNP2KGZQX12K	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N
optval_01JWV4TSJZX9SZZ0XZBXH2CPXV	S	opt_01JWV4TSK0G17XWSX0E9YYA3EJ	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N
optval_01JWV4TSJZQCE7N4AXE9XC0YVM	M	opt_01JWV4TSK0G17XWSX0E9YYA3EJ	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N
optval_01JWV4TSJZXNCE7YDG434E2CWY	L	opt_01JWV4TSK0G17XWSX0E9YYA3EJ	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N
optval_01JWV4TSK0WRZHBFDEP1X4SA7S	XL	opt_01JWV4TSK0G17XWSX0E9YYA3EJ	\N	2025-06-03 14:58:51.622+00	2025-06-03 14:58:51.622+00	\N
optval_01JWVQWBFBXXK5YF3352A6Q0PN	Default option value	opt_01JWVQWBFBZGDMQKB5F81MW19Q	\N	2025-06-03 20:31:45.652+00	2025-06-04 12:19:27.511+00	2025-06-04 12:19:27.461+00
optval_01JWXEMD9EXDC7S537588JQFAK	Default option value	opt_01JWXEMD9EWB2E6W7QP3HAZMGT	\N	2025-06-04 12:28:37.041+00	2025-06-04 12:29:38.464+00	2025-06-04 12:29:38.443+00
\.


--
-- Data for Name: product_sales_channel; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_sales_channel (product_id, sales_channel_id, id, created_at, updated_at, deleted_at) FROM stdin;
prod_01JWV4TSJNXGNTSQYWXRN0BS8Q	sc_01JWV4TGEKY1KA8QV18NEZMZQB	prodsc_01JWV4TSMEER5EB7ZY68YQPCXF	2025-06-03 14:58:51.661721+00	2025-06-03 14:58:51.661721+00	\N
prod_01JWV4TSJNM0KAYDWEKD05E4YZ	sc_01JWV4TGEKY1KA8QV18NEZMZQB	prodsc_01JWV4TSMF0JJ0X1797MR0GYEA	2025-06-03 14:58:51.661721+00	2025-06-03 14:58:51.661721+00	\N
prod_01JWV4TSJNKJ3H2G499Q2WSDK9	sc_01JWV4TGEKY1KA8QV18NEZMZQB	prodsc_01JWV4TSMFNQNR3DDT2B125EPF	2025-06-03 14:58:51.661721+00	2025-06-03 14:58:51.661721+00	\N
prod_01JWV4TSJN1D77B7S37SCBA7YR	sc_01JWV4TGEKY1KA8QV18NEZMZQB	prodsc_01JWV4TSMFEVJ7D6GY9SFZCMA7	2025-06-03 14:58:51.661721+00	2025-06-03 14:58:51.661721+00	\N
prod_01JWVQWBF8NKT9794TD62J7TDE	sc_01JWV4TGEKY1KA8QV18NEZMZQB	prodsc_01JWVQWBJA5Q4ZXQ2W1CCW9A31	2025-06-03 20:31:45.633326+00	2025-06-04 12:19:27.466+00	2025-06-04 12:19:27.465+00
prod_01JWXEMD9CR6P6P71VKJ62Q067	sc_01JWV4TGEKY1KA8QV18NEZMZQB	prodsc_01JWXEN1Z78X3SR99KDRAKQQ2E	2025-06-04 12:28:38.14714+00	2025-06-04 12:29:38.438+00	2025-06-04 12:29:38.437+00
prod_01JWV4TSJNXGNTSQYWXRN0BS8Q	sc_01JWXEQDAP899W2GYVTB514JZJ	prodsc_01JWXEQRSXDMP6PMSG8HRB8VAE	2025-06-04 12:30:27.812753+00	2025-06-04 12:30:27.812753+00	\N
prod_01JWV4TSJNM0KAYDWEKD05E4YZ	sc_01JWXEQDAP899W2GYVTB514JZJ	prodsc_01JWXEQRSX8HAY3DSFXN206ZRH	2025-06-04 12:30:27.812753+00	2025-06-04 12:30:27.812753+00	\N
\.


--
-- Data for Name: product_shipping_profile; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_shipping_profile (product_id, shipping_profile_id, id, created_at, updated_at, deleted_at) FROM stdin;
prod_01JWV4TSJNXGNTSQYWXRN0BS8Q	sp_01JWV4T5ZCH7VEWA4G6H6RY2AB	prodsp_01JWV4TSNGJWB016WWP6HVN1M9	2025-06-03 14:58:51.696609+00	2025-06-03 14:58:51.696609+00	\N
prod_01JWV4TSJNM0KAYDWEKD05E4YZ	sp_01JWV4T5ZCH7VEWA4G6H6RY2AB	prodsp_01JWV4TSNJEH69MERHB7MVYVKE	2025-06-03 14:58:51.696609+00	2025-06-03 14:58:51.696609+00	\N
prod_01JWV4TSJNKJ3H2G499Q2WSDK9	sp_01JWV4T5ZCH7VEWA4G6H6RY2AB	prodsp_01JWV4TSNJ9J99DV1A340V2JYE	2025-06-03 14:58:51.696609+00	2025-06-03 14:58:51.696609+00	\N
prod_01JWV4TSJN1D77B7S37SCBA7YR	sp_01JWV4T5ZCH7VEWA4G6H6RY2AB	prodsp_01JWV4TSNJBTYK5TBARRQHN5CN	2025-06-03 14:58:51.696609+00	2025-06-03 14:58:51.696609+00	\N
prod_01JWVQWBF8NKT9794TD62J7TDE	sp_01JWV4T5ZCH7VEWA4G6H6RY2AB	prodsp_01JWVQWBKT7PFX1R5JQDEQAAF4	2025-06-03 20:31:45.681369+00	2025-06-04 12:19:27.472+00	2025-06-04 12:19:27.471+00
prod_01JWXEMD9CR6P6P71VKJ62Q067	sp_01JWV4T5ZCH7VEWA4G6H6RY2AB	prodsp_01JWXEMS2VGPP9XKG7MKR9H62M	2025-06-04 12:28:49.407933+00	2025-06-04 12:29:38.436+00	2025-06-04 12:29:38.436+00
\.


--
-- Data for Name: product_tag; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_tag (id, value, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: product_tags; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_tags (product_id, product_tag_id) FROM stdin;
\.


--
-- Data for Name: product_type; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_type (id, value, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: product_variant; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_variant (id, title, sku, barcode, ean, upc, allow_backorder, manage_inventory, hs_code, origin_country, mid_code, material, weight, length, height, width, metadata, variant_rank, product_id, created_at, updated_at, deleted_at) FROM stdin;
variant_01JWV4TSQJEW728SWH4KAMAD1F	M / Black	SHIRT-M-BLACK	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJNXGNTSQYWXRN0BS8Q	2025-06-03 14:58:51.773+00	2025-06-03 14:58:51.773+00	\N
variant_01JWV4TSQJJ7PDMS8DH80MYRAB	M / White	SHIRT-M-WHITE	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJNXGNTSQYWXRN0BS8Q	2025-06-03 14:58:51.773+00	2025-06-03 14:58:51.773+00	\N
variant_01JWV4TSQKEQHQ88GQ6ZDAKA3D	L / Black	SHIRT-L-BLACK	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJNXGNTSQYWXRN0BS8Q	2025-06-03 14:58:51.773+00	2025-06-03 14:58:51.773+00	\N
variant_01JWV4TSQKXNXFCWE5S16ESSBD	L / White	SHIRT-L-WHITE	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJNXGNTSQYWXRN0BS8Q	2025-06-03 14:58:51.773+00	2025-06-03 14:58:51.773+00	\N
variant_01JWV4TSQMWKGB4S4FRVWJC924	XL / Black	SHIRT-XL-BLACK	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJNXGNTSQYWXRN0BS8Q	2025-06-03 14:58:51.773+00	2025-06-03 14:58:51.773+00	\N
variant_01JWV4TSQM9HX4FJP09870NQ6R	XL / White	SHIRT-XL-WHITE	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJNXGNTSQYWXRN0BS8Q	2025-06-03 14:58:51.773+00	2025-06-03 14:58:51.773+00	\N
variant_01JWV4TSQNKC5VKYV6ABVQFJJ8	S	SWEATSHIRT-S	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJNM0KAYDWEKD05E4YZ	2025-06-03 14:58:51.773+00	2025-06-03 14:58:51.773+00	\N
variant_01JWV4TSQNRY8C1FSNMX646E40	M	SWEATSHIRT-M	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJNM0KAYDWEKD05E4YZ	2025-06-03 14:58:51.774+00	2025-06-03 14:58:51.774+00	\N
variant_01JWV4TSQPH76V7N3MNTS34XJQ	L	SWEATSHIRT-L	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJNM0KAYDWEKD05E4YZ	2025-06-03 14:58:51.774+00	2025-06-03 14:58:51.774+00	\N
variant_01JWV4TSQPPQ5KXZAEAME2R49Y	XL	SWEATSHIRT-XL	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJNM0KAYDWEKD05E4YZ	2025-06-03 14:58:51.774+00	2025-06-03 14:58:51.774+00	\N
variant_01JWV4TSQPFX6DEF7DE7A4ZK21	S	SWEATPANTS-S	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJNKJ3H2G499Q2WSDK9	2025-06-03 14:58:51.774+00	2025-06-03 14:58:51.774+00	\N
variant_01JWV4TSQQ46F8SYWNCP6DE0K0	M	SWEATPANTS-M	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJNKJ3H2G499Q2WSDK9	2025-06-03 14:58:51.774+00	2025-06-03 14:58:51.774+00	\N
variant_01JWV4TSQQDVMEDJD3ECE02ZWH	L	SWEATPANTS-L	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJNKJ3H2G499Q2WSDK9	2025-06-03 14:58:51.774+00	2025-06-03 14:58:51.774+00	\N
variant_01JWV4TSQRSE8TK317NN7PMEEZ	XL	SWEATPANTS-XL	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJNKJ3H2G499Q2WSDK9	2025-06-03 14:58:51.774+00	2025-06-03 14:58:51.774+00	\N
variant_01JWV4TSQS5PTK4X805MFE82DC	S	SHORTS-S	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJN1D77B7S37SCBA7YR	2025-06-03 14:58:51.774+00	2025-06-03 14:58:51.774+00	\N
variant_01JWV4TSQT3JCJMVVDWE9SNC22	M	SHORTS-M	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJN1D77B7S37SCBA7YR	2025-06-03 14:58:51.774+00	2025-06-03 14:58:51.774+00	\N
variant_01JWV4TSQVCZGJG3S56F620CZN	L	SHORTS-L	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJN1D77B7S37SCBA7YR	2025-06-03 14:58:51.774+00	2025-06-03 14:58:51.774+00	\N
variant_01JWV4TSQVQYVZN23EHZ526EQ7	XL	SHORTS-XL	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJN1D77B7S37SCBA7YR	2025-06-03 14:58:51.774+00	2025-06-03 14:58:51.774+00	\N
variant_01JWV4TSQGFGZWMM2ANBP1HV4W	S / Black	SHIRT-S-BLACK	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJNXGNTSQYWXRN0BS8Q	2025-06-03 14:58:51.772+00	2025-06-03 14:58:51.772+00	\N
variant_01JWV4TSQH1EYS9C0AJ4S0795Z	S / White	SHIRT-S-WHITE	\N	\N	\N	f	t	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWV4TSJNXGNTSQYWXRN0BS8Q	2025-06-03 14:58:51.773+00	2025-06-03 14:58:51.773+00	\N
variant_01JWVQWBT2A6CG3ZBKQ9EPXNJT	Saree Blue	\N	\N	\N	\N	t	t	\N	in	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWVQWBF8NKT9794TD62J7TDE	2025-06-03 20:31:45.987+00	2025-06-04 12:19:27.489+00	2025-06-04 12:19:27.461+00
variant_01JWXEMDN814FWGTMX586DJJ9E	Formals H&M	\N	\N	\N	\N	f	f	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	prod_01JWXEMD9CR6P6P71VKJ62Q067	2025-06-04 12:28:37.417+00	2025-06-04 12:29:38.453+00	2025-06-04 12:29:38.443+00
\.


--
-- Data for Name: product_variant_inventory_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_variant_inventory_item (variant_id, inventory_item_id, id, required_quantity, created_at, updated_at, deleted_at) FROM stdin;
variant_01JWV4TSQGFGZWMM2ANBP1HV4W	iitem_01JWV4TST43FSD0MYZA4WJS1D9	pvitem_01JWV4TSW1SJW703T9VT7CHB8Y	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQH1EYS9C0AJ4S0795Z	iitem_01JWV4TST4MJ7TA18Z86AMEK73	pvitem_01JWV4TSW2VEMX7RNZ9ZSVV9CS	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQJEW728SWH4KAMAD1F	iitem_01JWV4TST56TP2ZWQDYW71XD2Q	pvitem_01JWV4TSW29SV1440T2JJPGZ5C	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQJJ7PDMS8DH80MYRAB	iitem_01JWV4TST5TDRX9MV5QZQGYAXX	pvitem_01JWV4TSW2X603018V4QHJWQVS	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQKEQHQ88GQ6ZDAKA3D	iitem_01JWV4TST5TEPWMM1KQC3MEQGE	pvitem_01JWV4TSW30R5NSP49ZQ566W19	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQKXNXFCWE5S16ESSBD	iitem_01JWV4TST64TXRDFMH1A8QZP6G	pvitem_01JWV4TSW3N253F6F06Z82FR1P	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQMWKGB4S4FRVWJC924	iitem_01JWV4TST6BBQTBW4Y41NX1Q6T	pvitem_01JWV4TSW35N52QZX394JSN7QQ	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQM9HX4FJP09870NQ6R	iitem_01JWV4TST6CEMNMXS8SZ2GRRBB	pvitem_01JWV4TSW34RFJZQKEM4MPV9VP	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQNKC5VKYV6ABVQFJJ8	iitem_01JWV4TST7CN4S4XVEPMND5XE3	pvitem_01JWV4TSW3A17XWHRSX69Q8W3E	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQNRY8C1FSNMX646E40	iitem_01JWV4TST7QN9GXS7RKE03EXV6	pvitem_01JWV4TSW4A5CA9FX6KN9N2Y6N	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQPH76V7N3MNTS34XJQ	iitem_01JWV4TST8GYSYNAY1Q5WN0943	pvitem_01JWV4TSW41J6K186M2J72RZV7	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQPPQ5KXZAEAME2R49Y	iitem_01JWV4TST82NJFWE5MHQAGFZ6B	pvitem_01JWV4TSW5NSYJ5MW4MHDJCSSV	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQPFX6DEF7DE7A4ZK21	iitem_01JWV4TST96QSEAR6M0Y2W28DH	pvitem_01JWV4TSW5KA7YQ6Y9EEND5GC3	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQQ46F8SYWNCP6DE0K0	iitem_01JWV4TST9H496JY2DD0MV9K3Z	pvitem_01JWV4TSW5CYRZM0DBNFZZGSMR	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQQDVMEDJD3ECE02ZWH	iitem_01JWV4TST97GAW9HXCJW2ASQXT	pvitem_01JWV4TSW6J6KMGDSK9R3W1AAH	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQRSE8TK317NN7PMEEZ	iitem_01JWV4TSTAN15JE9Q28009YAPD	pvitem_01JWV4TSW627RC6TJ06ZP7A6K6	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQS5PTK4X805MFE82DC	iitem_01JWV4TSTA4T9FCEAYWE7GSQ4F	pvitem_01JWV4TSW608468GMXTB0KW53C	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQT3JCJMVVDWE9SNC22	iitem_01JWV4TSTAB56CTWMYAGJ81A90	pvitem_01JWV4TSW7Z9WB73EBD4PD7YQS	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQVCZGJG3S56F620CZN	iitem_01JWV4TSTBMZ07TQN1G87TVMZ9	pvitem_01JWV4TSW7HFAXQH502697H71K	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWV4TSQVQYVZN23EHZ526EQ7	iitem_01JWV4TSTBRD05H3ZZ76X9PE3X	pvitem_01JWV4TSW7GBDNNTEW2SFMRVXY	1	2025-06-03 14:58:51.905169+00	2025-06-03 14:58:51.905169+00	\N
variant_01JWVQWBT2A6CG3ZBKQ9EPXNJT	iitem_01JWVQWBWPNV7BR1QY6ANNJXN9	pvitem_01JWX727MM8RNMA842N9ZXY04B	100	2025-06-03 20:31:46.059259+00	2025-06-04 12:19:27.438+00	2025-06-04 12:19:27.437+00
\.


--
-- Data for Name: product_variant_option; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_variant_option (variant_id, option_value_id) FROM stdin;
variant_01JWV4TSQGFGZWMM2ANBP1HV4W	optval_01JWV4TSJRQVCEZ7J791F1G2EJ
variant_01JWV4TSQGFGZWMM2ANBP1HV4W	optval_01JWV4TSJSMEBYTDPH1J2YC1R6
variant_01JWV4TSQH1EYS9C0AJ4S0795Z	optval_01JWV4TSJRQVCEZ7J791F1G2EJ
variant_01JWV4TSQH1EYS9C0AJ4S0795Z	optval_01JWV4TSJTN4CAE18D934HZ09Q
variant_01JWV4TSQJEW728SWH4KAMAD1F	optval_01JWV4TSJSS7ZZXMMRXF99W8G3
variant_01JWV4TSQJEW728SWH4KAMAD1F	optval_01JWV4TSJSMEBYTDPH1J2YC1R6
variant_01JWV4TSQJJ7PDMS8DH80MYRAB	optval_01JWV4TSJSS7ZZXMMRXF99W8G3
variant_01JWV4TSQJJ7PDMS8DH80MYRAB	optval_01JWV4TSJTN4CAE18D934HZ09Q
variant_01JWV4TSQKEQHQ88GQ6ZDAKA3D	optval_01JWV4TSJSJ9YTDASCBD0GN8X1
variant_01JWV4TSQKEQHQ88GQ6ZDAKA3D	optval_01JWV4TSJSMEBYTDPH1J2YC1R6
variant_01JWV4TSQKXNXFCWE5S16ESSBD	optval_01JWV4TSJSJ9YTDASCBD0GN8X1
variant_01JWV4TSQKXNXFCWE5S16ESSBD	optval_01JWV4TSJTN4CAE18D934HZ09Q
variant_01JWV4TSQMWKGB4S4FRVWJC924	optval_01JWV4TSJS1A27SKKQY3P19CK9
variant_01JWV4TSQMWKGB4S4FRVWJC924	optval_01JWV4TSJSMEBYTDPH1J2YC1R6
variant_01JWV4TSQM9HX4FJP09870NQ6R	optval_01JWV4TSJS1A27SKKQY3P19CK9
variant_01JWV4TSQM9HX4FJP09870NQ6R	optval_01JWV4TSJTN4CAE18D934HZ09Q
variant_01JWV4TSQNKC5VKYV6ABVQFJJ8	optval_01JWV4TSJW8E2W99TG387N0R5B
variant_01JWV4TSQNRY8C1FSNMX646E40	optval_01JWV4TSJWWAN82P3GJPESMH4F
variant_01JWV4TSQPH76V7N3MNTS34XJQ	optval_01JWV4TSJXNWM5ZS1M1X8YE0QM
variant_01JWV4TSQPPQ5KXZAEAME2R49Y	optval_01JWV4TSJX0BDA3Z0Q77PAQ5PY
variant_01JWV4TSQPFX6DEF7DE7A4ZK21	optval_01JWV4TSJYV4TZEWQNEZDR9G5G
variant_01JWV4TSQQ46F8SYWNCP6DE0K0	optval_01JWV4TSJY17HT1WPTQ0XFEPDP
variant_01JWV4TSQQDVMEDJD3ECE02ZWH	optval_01JWV4TSJYN3Z4KN3D85RCCH0M
variant_01JWV4TSQRSE8TK317NN7PMEEZ	optval_01JWV4TSJYCZPBCSYEKWNMREMQ
variant_01JWV4TSQS5PTK4X805MFE82DC	optval_01JWV4TSJZX9SZZ0XZBXH2CPXV
variant_01JWV4TSQT3JCJMVVDWE9SNC22	optval_01JWV4TSJZQCE7N4AXE9XC0YVM
variant_01JWV4TSQVCZGJG3S56F620CZN	optval_01JWV4TSJZXNCE7YDG434E2CWY
variant_01JWV4TSQVQYVZN23EHZ526EQ7	optval_01JWV4TSK0WRZHBFDEP1X4SA7S
variant_01JWVQWBT2A6CG3ZBKQ9EPXNJT	optval_01JWVQWBFBXXK5YF3352A6Q0PN
variant_01JWXEMDN814FWGTMX586DJJ9E	optval_01JWXEMD9EXDC7S537588JQFAK
\.


--
-- Data for Name: product_variant_price_set; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_variant_price_set (variant_id, price_set_id, id, created_at, updated_at, deleted_at) FROM stdin;
variant_01JWV4TSQGFGZWMM2ANBP1HV4W	pset_01JWV4TSX6QX2Y0ZM9F1GJJYS2	pvps_01JWV4TT01X5M2A7A2EZVA19VW	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQH1EYS9C0AJ4S0795Z	pset_01JWV4TSX7EY80CHQ02K1KCFK9	pvps_01JWV4TT020BCWE06DQFM78XWJ	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQJEW728SWH4KAMAD1F	pset_01JWV4TSX8YRSF0TCN79RRV8B7	pvps_01JWV4TT02Q5JX15NTRZMPEYF4	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQJJ7PDMS8DH80MYRAB	pset_01JWV4TSX9QGYY40SS0TH8ZG52	pvps_01JWV4TT0211TA47RYGDC7VZSH	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQKEQHQ88GQ6ZDAKA3D	pset_01JWV4TSXA35SYS5QRQDPZ0EF7	pvps_01JWV4TT0369YHBJNBBA1SSX56	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQKXNXFCWE5S16ESSBD	pset_01JWV4TSXBNY3BG3Z275W8YAJ0	pvps_01JWV4TT03SN6PCE54PQ0WNDMD	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQMWKGB4S4FRVWJC924	pset_01JWV4TSXC4KVGSQDCR30TM0JE	pvps_01JWV4TT03FSM3CM0GMC70H0QT	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQM9HX4FJP09870NQ6R	pset_01JWV4TSXDAQ2G92SESRCN4VQF	pvps_01JWV4TT03A73GCWCTC3TQ2RZ2	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQNKC5VKYV6ABVQFJJ8	pset_01JWV4TSXES02Y4FPA23X67WB3	pvps_01JWV4TT04VWMBV1Z7Q4DZ42Y1	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQNRY8C1FSNMX646E40	pset_01JWV4TSXFAKHBVZ9YXPTXXA6Z	pvps_01JWV4TT04BR7MTWC6WSHCK6JH	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQPH76V7N3MNTS34XJQ	pset_01JWV4TSXH47SHDS2THKNSA0ZM	pvps_01JWV4TT042HH4BQJS79MDB0R1	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQPPQ5KXZAEAME2R49Y	pset_01JWV4TSXJJTC9GK9KQ384VGGQ	pvps_01JWV4TT05A3G144DD12WW4ETQ	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQPFX6DEF7DE7A4ZK21	pset_01JWV4TSXKQGRAM3N0WAJGCAA6	pvps_01JWV4TT0522PYQ3MB3YZ9795C	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQQ46F8SYWNCP6DE0K0	pset_01JWV4TSXMJ1FBPJNMKHX2HZPH	pvps_01JWV4TT0567YKB0V2QGT6RBAS	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQQDVMEDJD3ECE02ZWH	pset_01JWV4TSXMYG4XTXCW2XBJ97HP	pvps_01JWV4TT0564C7WNFPTNF3AM84	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQRSE8TK317NN7PMEEZ	pset_01JWV4TSXN62ZEZVQYN0TY343Y	pvps_01JWV4TT0570SZG5SGA94NZ44H	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQS5PTK4X805MFE82DC	pset_01JWV4TSXNQF2JD9X62FYABV1M	pvps_01JWV4TT05Z49N53WHMATQ45GD	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQT3JCJMVVDWE9SNC22	pset_01JWV4TSXP0DTP8KCQY6PJSCBH	pvps_01JWV4TT05YFSPMT1ZSNG3XHZ6	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQVCZGJG3S56F620CZN	pset_01JWV4TSXPQRY314H7W8HFVNXB	pvps_01JWV4TT06P846ZSM8BM0AM454	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWV4TSQVQYVZN23EHZ526EQ7	pset_01JWV4TSXQCB71DDGXW6TJWQ84	pvps_01JWV4TT06BEWSZHNSTDVA4EBC	2025-06-03 14:58:52.033274+00	2025-06-03 14:58:52.033274+00	\N
variant_01JWVQWBT2A6CG3ZBKQ9EPXNJT	pset_01JWVQWC4HW3JY9D5HF7PNPK4C	pvps_01JWVQWC8BKMGAYM3ACKDPDADM	2025-06-03 20:31:46.32368+00	2025-06-04 12:19:27.469+00	2025-06-04 12:19:27.468+00
variant_01JWXEMDN814FWGTMX586DJJ9E	pset_01JWXEMDSCEKKKKQWP8SNEQ9QT	pvps_01JWXEMDW5MHPYYC93YE0JE4F0	2025-06-04 12:28:38.501832+00	2025-06-04 12:29:38.435+00	2025-06-04 12:29:38.435+00
\.


--
-- Data for Name: promotion; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.promotion (id, code, campaign_id, is_automatic, type, created_at, updated_at, deleted_at, status) FROM stdin;
\.


--
-- Data for Name: promotion_application_method; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.promotion_application_method (id, value, raw_value, max_quantity, apply_to_quantity, buy_rules_min_quantity, type, target_type, allocation, promotion_id, created_at, updated_at, deleted_at, currency_code) FROM stdin;
\.


--
-- Data for Name: promotion_campaign; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.promotion_campaign (id, name, description, campaign_identifier, starts_at, ends_at, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: promotion_campaign_budget; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.promotion_campaign_budget (id, type, campaign_id, "limit", raw_limit, used, raw_used, created_at, updated_at, deleted_at, currency_code) FROM stdin;
\.


--
-- Data for Name: promotion_promotion_rule; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.promotion_promotion_rule (promotion_id, promotion_rule_id) FROM stdin;
\.


--
-- Data for Name: promotion_rule; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.promotion_rule (id, description, attribute, operator, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: promotion_rule_value; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.promotion_rule_value (id, promotion_rule_id, value, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: provider_identity; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.provider_identity (id, entity_id, provider, auth_identity_id, user_metadata, provider_metadata, created_at, updated_at, deleted_at) FROM stdin;
01JWV57PYD5R2FYVJB0MZQ5YA5	rohittank1226@gmail.com	emailpass	authid_01JWV57PYF6ACA70S4WY9405EM	\N	{"password": "c2NyeXB0AA8AAAAIAAAAAdU3yR2gZU9K0MezwihbD61Zy8rISFyEqmAHn03kwmRQGz0ji/5tcl3KsR16jx+JouLFtAILG52ZBqgcqxkEtGpaOeLDuCRuu41f6+CkzeoO"}	2025-06-03 15:05:54.896+00	2025-06-03 15:05:54.896+00	\N
01JWVJMGSR556DDMK0EVQQYSR1	carl@stephen.com	emailpass	authid_01JWVJMGSSZC3MGY2DTRYXRK3D	\N	{"password": "c2NyeXB0AA8AAAAIAAAAAYFEboS+WLt+lVwo1NE7O5E6VfwlFZJ/uvYEuIBpSyw2FLhXarmufxtsJPfm9ZZV5/G2hJhavno42PveiWVTSomvAcpgurDEJmhS5yl932PD"}	2025-06-03 19:00:06.073+00	2025-06-03 19:00:06.073+00	\N
01JWX6GJ9VZ1VSNBWXY2H2GSQN	rahul@gowda.com	emailpass	authid_01JWX6GJ9V34BN9VCAMC7E4M50	\N	{"password": "c2NyeXB0AA8AAAAIAAAAAY0wMijRXIGcimhrqPgCcUGYXsLc9C63f+IhqjFTvQqmuLP8Pxm8/VB02XChzMBO3CsbRaiY7c6IHdBKcG6RuiX+Y3JD9wqOCWjUebVTT0wX"}	2025-06-04 10:06:42.492+00	2025-06-04 10:06:42.492+00	\N
\.


--
-- Data for Name: publishable_api_key_sales_channel; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.publishable_api_key_sales_channel (publishable_key_id, sales_channel_id, id, created_at, updated_at, deleted_at) FROM stdin;
apk_01JWV4TSGAH4MMF9MAYTD05PM5	sc_01JWV4TGEKY1KA8QV18NEZMZQB	pksc_01JWV4TSGSP0ZGVF5K8V21YNYN	2025-06-03 14:58:51.545535+00	2025-06-03 14:58:51.545535+00	\N
apk_01JWXEST16C42RXRSQQ202AXWP	sc_01JWXEQDAP899W2GYVTB514JZJ	pksc_01JWXET30N0YPNH2XX77A84DJN	2025-06-04 12:31:43.159127+00	2025-06-04 12:31:43.159127+00	\N
\.


--
-- Data for Name: refund; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.refund (id, amount, raw_amount, payment_id, created_at, updated_at, deleted_at, created_by, metadata, refund_reason_id, note) FROM stdin;
\.


--
-- Data for Name: refund_reason; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.refund_reason (id, label, description, metadata, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: region; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.region (id, name, currency_code, metadata, created_at, updated_at, deleted_at, automatic_taxes) FROM stdin;
reg_01JWVM9M78A5HRX4X16T42PNW3	India	inr	\N	2025-06-03 19:29:06.292+00	2025-06-03 19:29:06.292+00	\N	t
reg_01JWV4TS6156VBKQ8GPVZ8ZH5M	Europe	eur	\N	2025-06-03 14:58:51.214+00	2025-06-03 19:30:22.378+00	2025-06-03 19:30:22.378+00	t
\.


--
-- Data for Name: region_country; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.region_country (iso_2, iso_3, num_code, name, display_name, region_id, metadata, created_at, updated_at, deleted_at) FROM stdin;
af	afg	004	AFGHANISTAN	Afghanistan	\N	\N	2025-06-03 14:58:25.123+00	2025-06-03 14:58:25.123+00	\N
al	alb	008	ALBANIA	Albania	\N	\N	2025-06-03 14:58:25.13+00	2025-06-03 14:58:25.13+00	\N
dz	dza	012	ALGERIA	Algeria	\N	\N	2025-06-03 14:58:25.13+00	2025-06-03 14:58:25.13+00	\N
as	asm	016	AMERICAN SAMOA	American Samoa	\N	\N	2025-06-03 14:58:25.13+00	2025-06-03 14:58:25.13+00	\N
ad	and	020	ANDORRA	Andorra	\N	\N	2025-06-03 14:58:25.13+00	2025-06-03 14:58:25.13+00	\N
ao	ago	024	ANGOLA	Angola	\N	\N	2025-06-03 14:58:25.131+00	2025-06-03 14:58:25.131+00	\N
ai	aia	660	ANGUILLA	Anguilla	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
aq	ata	010	ANTARCTICA	Antarctica	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
ag	atg	028	ANTIGUA AND BARBUDA	Antigua and Barbuda	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
ar	arg	032	ARGENTINA	Argentina	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
am	arm	051	ARMENIA	Armenia	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
aw	abw	533	ARUBA	Aruba	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
au	aus	036	AUSTRALIA	Australia	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
at	aut	040	AUSTRIA	Austria	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
az	aze	031	AZERBAIJAN	Azerbaijan	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
bs	bhs	044	BAHAMAS	Bahamas	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
bh	bhr	048	BAHRAIN	Bahrain	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
bd	bgd	050	BANGLADESH	Bangladesh	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
bb	brb	052	BARBADOS	Barbados	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
by	blr	112	BELARUS	Belarus	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
be	bel	056	BELGIUM	Belgium	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
bz	blz	084	BELIZE	Belize	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
bj	ben	204	BENIN	Benin	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
bm	bmu	060	BERMUDA	Bermuda	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
bt	btn	064	BHUTAN	Bhutan	\N	\N	2025-06-03 14:58:25.132+00	2025-06-03 14:58:25.132+00	\N
bo	bol	068	BOLIVIA	Bolivia	\N	\N	2025-06-03 14:58:25.133+00	2025-06-03 14:58:25.133+00	\N
bq	bes	535	BONAIRE, SINT EUSTATIUS AND SABA	Bonaire, Sint Eustatius and Saba	\N	\N	2025-06-03 14:58:25.133+00	2025-06-03 14:58:25.133+00	\N
ba	bih	070	BOSNIA AND HERZEGOVINA	Bosnia and Herzegovina	\N	\N	2025-06-03 14:58:25.133+00	2025-06-03 14:58:25.133+00	\N
bw	bwa	072	BOTSWANA	Botswana	\N	\N	2025-06-03 14:58:25.133+00	2025-06-03 14:58:25.133+00	\N
bv	bvd	074	BOUVET ISLAND	Bouvet Island	\N	\N	2025-06-03 14:58:25.133+00	2025-06-03 14:58:25.133+00	\N
br	bra	076	BRAZIL	Brazil	\N	\N	2025-06-03 14:58:25.133+00	2025-06-03 14:58:25.133+00	\N
io	iot	086	BRITISH INDIAN OCEAN TERRITORY	British Indian Ocean Territory	\N	\N	2025-06-03 14:58:25.133+00	2025-06-03 14:58:25.133+00	\N
bn	brn	096	BRUNEI DARUSSALAM	Brunei Darussalam	\N	\N	2025-06-03 14:58:25.133+00	2025-06-03 14:58:25.133+00	\N
bg	bgr	100	BULGARIA	Bulgaria	\N	\N	2025-06-03 14:58:25.133+00	2025-06-03 14:58:25.133+00	\N
bf	bfa	854	BURKINA FASO	Burkina Faso	\N	\N	2025-06-03 14:58:25.133+00	2025-06-03 14:58:25.133+00	\N
bi	bdi	108	BURUNDI	Burundi	\N	\N	2025-06-03 14:58:25.133+00	2025-06-03 14:58:25.133+00	\N
kh	khm	116	CAMBODIA	Cambodia	\N	\N	2025-06-03 14:58:25.133+00	2025-06-03 14:58:25.133+00	\N
cm	cmr	120	CAMEROON	Cameroon	\N	\N	2025-06-03 14:58:25.134+00	2025-06-03 14:58:25.134+00	\N
ca	can	124	CANADA	Canada	\N	\N	2025-06-03 14:58:25.134+00	2025-06-03 14:58:25.134+00	\N
cv	cpv	132	CAPE VERDE	Cape Verde	\N	\N	2025-06-03 14:58:25.134+00	2025-06-03 14:58:25.134+00	\N
ky	cym	136	CAYMAN ISLANDS	Cayman Islands	\N	\N	2025-06-03 14:58:25.134+00	2025-06-03 14:58:25.134+00	\N
cf	caf	140	CENTRAL AFRICAN REPUBLIC	Central African Republic	\N	\N	2025-06-03 14:58:25.134+00	2025-06-03 14:58:25.134+00	\N
td	tcd	148	CHAD	Chad	\N	\N	2025-06-03 14:58:25.134+00	2025-06-03 14:58:25.134+00	\N
cl	chl	152	CHILE	Chile	\N	\N	2025-06-03 14:58:25.134+00	2025-06-03 14:58:25.134+00	\N
cn	chn	156	CHINA	China	\N	\N	2025-06-03 14:58:25.134+00	2025-06-03 14:58:25.134+00	\N
cx	cxr	162	CHRISTMAS ISLAND	Christmas Island	\N	\N	2025-06-03 14:58:25.134+00	2025-06-03 14:58:25.134+00	\N
cc	cck	166	COCOS (KEELING) ISLANDS	Cocos (Keeling) Islands	\N	\N	2025-06-03 14:58:25.134+00	2025-06-03 14:58:25.134+00	\N
co	col	170	COLOMBIA	Colombia	\N	\N	2025-06-03 14:58:25.134+00	2025-06-03 14:58:25.134+00	\N
km	com	174	COMOROS	Comoros	\N	\N	2025-06-03 14:58:25.135+00	2025-06-03 14:58:25.135+00	\N
cg	cog	178	CONGO	Congo	\N	\N	2025-06-03 14:58:25.135+00	2025-06-03 14:58:25.135+00	\N
cd	cod	180	CONGO, THE DEMOCRATIC REPUBLIC OF THE	Congo, the Democratic Republic of the	\N	\N	2025-06-03 14:58:25.135+00	2025-06-03 14:58:25.135+00	\N
ck	cok	184	COOK ISLANDS	Cook Islands	\N	\N	2025-06-03 14:58:25.135+00	2025-06-03 14:58:25.135+00	\N
cr	cri	188	COSTA RICA	Costa Rica	\N	\N	2025-06-03 14:58:25.138+00	2025-06-03 14:58:25.138+00	\N
ci	civ	384	COTE D'IVOIRE	Cote D'Ivoire	\N	\N	2025-06-03 14:58:25.139+00	2025-06-03 14:58:25.139+00	\N
hr	hrv	191	CROATIA	Croatia	\N	\N	2025-06-03 14:58:25.139+00	2025-06-03 14:58:25.139+00	\N
cu	cub	192	CUBA	Cuba	\N	\N	2025-06-03 14:58:25.139+00	2025-06-03 14:58:25.139+00	\N
cw	cuw	531	CURAÇAO	Curaçao	\N	\N	2025-06-03 14:58:25.139+00	2025-06-03 14:58:25.139+00	\N
cy	cyp	196	CYPRUS	Cyprus	\N	\N	2025-06-03 14:58:25.139+00	2025-06-03 14:58:25.139+00	\N
cz	cze	203	CZECH REPUBLIC	Czech Republic	\N	\N	2025-06-03 14:58:25.139+00	2025-06-03 14:58:25.139+00	\N
dj	dji	262	DJIBOUTI	Djibouti	\N	\N	2025-06-03 14:58:25.139+00	2025-06-03 14:58:25.139+00	\N
dm	dma	212	DOMINICA	Dominica	\N	\N	2025-06-03 14:58:25.139+00	2025-06-03 14:58:25.139+00	\N
do	dom	214	DOMINICAN REPUBLIC	Dominican Republic	\N	\N	2025-06-03 14:58:25.139+00	2025-06-03 14:58:25.139+00	\N
ec	ecu	218	ECUADOR	Ecuador	\N	\N	2025-06-03 14:58:25.139+00	2025-06-03 14:58:25.139+00	\N
eg	egy	818	EGYPT	Egypt	\N	\N	2025-06-03 14:58:25.139+00	2025-06-03 14:58:25.139+00	\N
sv	slv	222	EL SALVADOR	El Salvador	\N	\N	2025-06-03 14:58:25.139+00	2025-06-03 14:58:25.139+00	\N
gq	gnq	226	EQUATORIAL GUINEA	Equatorial Guinea	\N	\N	2025-06-03 14:58:25.139+00	2025-06-03 14:58:25.139+00	\N
er	eri	232	ERITREA	Eritrea	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
ee	est	233	ESTONIA	Estonia	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
et	eth	231	ETHIOPIA	Ethiopia	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
fk	flk	238	FALKLAND ISLANDS (MALVINAS)	Falkland Islands (Malvinas)	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
fo	fro	234	FAROE ISLANDS	Faroe Islands	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
fj	fji	242	FIJI	Fiji	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
fi	fin	246	FINLAND	Finland	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
gf	guf	254	FRENCH GUIANA	French Guiana	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
pf	pyf	258	FRENCH POLYNESIA	French Polynesia	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
tf	atf	260	FRENCH SOUTHERN TERRITORIES	French Southern Territories	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
ga	gab	266	GABON	Gabon	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
gm	gmb	270	GAMBIA	Gambia	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
ge	geo	268	GEORGIA	Georgia	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
gh	gha	288	GHANA	Ghana	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
gi	gib	292	GIBRALTAR	Gibraltar	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
gr	grc	300	GREECE	Greece	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
gl	grl	304	GREENLAND	Greenland	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
gd	grd	308	GRENADA	Grenada	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
gp	glp	312	GUADELOUPE	Guadeloupe	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
gu	gum	316	GUAM	Guam	\N	\N	2025-06-03 14:58:25.14+00	2025-06-03 14:58:25.14+00	\N
gt	gtm	320	GUATEMALA	Guatemala	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
gg	ggy	831	GUERNSEY	Guernsey	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
gn	gin	324	GUINEA	Guinea	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
gw	gnb	624	GUINEA-BISSAU	Guinea-Bissau	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
gy	guy	328	GUYANA	Guyana	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
ht	hti	332	HAITI	Haiti	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
hm	hmd	334	HEARD ISLAND AND MCDONALD ISLANDS	Heard Island And Mcdonald Islands	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
va	vat	336	HOLY SEE (VATICAN CITY STATE)	Holy See (Vatican City State)	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
hn	hnd	340	HONDURAS	Honduras	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
hk	hkg	344	HONG KONG	Hong Kong	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
hu	hun	348	HUNGARY	Hungary	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
is	isl	352	ICELAND	Iceland	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
id	idn	360	INDONESIA	Indonesia	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
ir	irn	364	IRAN, ISLAMIC REPUBLIC OF	Iran, Islamic Republic of	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
iq	irq	368	IRAQ	Iraq	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
ie	irl	372	IRELAND	Ireland	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
im	imn	833	ISLE OF MAN	Isle Of Man	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
il	isr	376	ISRAEL	Israel	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
jm	jam	388	JAMAICA	Jamaica	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
jp	jpn	392	JAPAN	Japan	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
je	jey	832	JERSEY	Jersey	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
jo	jor	400	JORDAN	Jordan	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
kz	kaz	398	KAZAKHSTAN	Kazakhstan	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
ke	ken	404	KENYA	Kenya	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
ki	kir	296	KIRIBATI	Kiribati	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
kp	prk	408	KOREA, DEMOCRATIC PEOPLE'S REPUBLIC OF	Korea, Democratic People's Republic of	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
kr	kor	410	KOREA, REPUBLIC OF	Korea, Republic of	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
xk	xkx	900	KOSOVO	Kosovo	\N	\N	2025-06-03 14:58:25.141+00	2025-06-03 14:58:25.141+00	\N
kw	kwt	414	KUWAIT	Kuwait	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
kg	kgz	417	KYRGYZSTAN	Kyrgyzstan	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
la	lao	418	LAO PEOPLE'S DEMOCRATIC REPUBLIC	Lao People's Democratic Republic	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
lv	lva	428	LATVIA	Latvia	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
lb	lbn	422	LEBANON	Lebanon	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
ls	lso	426	LESOTHO	Lesotho	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
lr	lbr	430	LIBERIA	Liberia	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
ly	lby	434	LIBYA	Libya	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
li	lie	438	LIECHTENSTEIN	Liechtenstein	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
lt	ltu	440	LITHUANIA	Lithuania	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
lu	lux	442	LUXEMBOURG	Luxembourg	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
mo	mac	446	MACAO	Macao	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
mg	mdg	450	MADAGASCAR	Madagascar	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
mw	mwi	454	MALAWI	Malawi	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
my	mys	458	MALAYSIA	Malaysia	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
mv	mdv	462	MALDIVES	Maldives	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
ml	mli	466	MALI	Mali	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
mt	mlt	470	MALTA	Malta	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
mh	mhl	584	MARSHALL ISLANDS	Marshall Islands	\N	\N	2025-06-03 14:58:25.142+00	2025-06-03 14:58:25.142+00	\N
mq	mtq	474	MARTINIQUE	Martinique	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.143+00	\N
mr	mrt	478	MAURITANIA	Mauritania	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.143+00	\N
mu	mus	480	MAURITIUS	Mauritius	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.143+00	\N
yt	myt	175	MAYOTTE	Mayotte	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.143+00	\N
mx	mex	484	MEXICO	Mexico	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.143+00	\N
fm	fsm	583	MICRONESIA, FEDERATED STATES OF	Micronesia, Federated States of	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.143+00	\N
md	mda	498	MOLDOVA, REPUBLIC OF	Moldova, Republic of	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.143+00	\N
mc	mco	492	MONACO	Monaco	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.143+00	\N
mn	mng	496	MONGOLIA	Mongolia	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.143+00	\N
me	mne	499	MONTENEGRO	Montenegro	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.143+00	\N
ms	msr	500	MONTSERRAT	Montserrat	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.143+00	\N
ma	mar	504	MOROCCO	Morocco	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.143+00	\N
mz	moz	508	MOZAMBIQUE	Mozambique	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.143+00	\N
mm	mmr	104	MYANMAR	Myanmar	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.143+00	\N
na	nam	516	NAMIBIA	Namibia	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.143+00	\N
nr	nru	520	NAURU	Nauru	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.143+00	\N
np	npl	524	NEPAL	Nepal	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.143+00	\N
nl	nld	528	NETHERLANDS	Netherlands	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.143+00	\N
nc	ncl	540	NEW CALEDONIA	New Caledonia	\N	\N	2025-06-03 14:58:25.143+00	2025-06-03 14:58:25.144+00	\N
nz	nzl	554	NEW ZEALAND	New Zealand	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
ni	nic	558	NICARAGUA	Nicaragua	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
ne	ner	562	NIGER	Niger	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
ng	nga	566	NIGERIA	Nigeria	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
nu	niu	570	NIUE	Niue	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
nf	nfk	574	NORFOLK ISLAND	Norfolk Island	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
mk	mkd	807	NORTH MACEDONIA	North Macedonia	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
mp	mnp	580	NORTHERN MARIANA ISLANDS	Northern Mariana Islands	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
no	nor	578	NORWAY	Norway	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
om	omn	512	OMAN	Oman	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
pk	pak	586	PAKISTAN	Pakistan	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
pw	plw	585	PALAU	Palau	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
ps	pse	275	PALESTINIAN TERRITORY, OCCUPIED	Palestinian Territory, Occupied	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
pa	pan	591	PANAMA	Panama	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
pg	png	598	PAPUA NEW GUINEA	Papua New Guinea	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
py	pry	600	PARAGUAY	Paraguay	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
pe	per	604	PERU	Peru	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
ph	phl	608	PHILIPPINES	Philippines	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
pn	pcn	612	PITCAIRN	Pitcairn	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
pl	pol	616	POLAND	Poland	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
pt	prt	620	PORTUGAL	Portugal	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
pr	pri	630	PUERTO RICO	Puerto Rico	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
qa	qat	634	QATAR	Qatar	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
re	reu	638	REUNION	Reunion	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
ro	rom	642	ROMANIA	Romania	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
in	ind	356	INDIA	India	reg_01JWVM9M78A5HRX4X16T42PNW3	\N	2025-06-03 14:58:25.141+00	2025-06-03 19:29:06.292+00	\N
ru	rus	643	RUSSIAN FEDERATION	Russian Federation	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
rw	rwa	646	RWANDA	Rwanda	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
bl	blm	652	SAINT BARTHÉLEMY	Saint Barthélemy	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
sh	shn	654	SAINT HELENA	Saint Helena	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
kn	kna	659	SAINT KITTS AND NEVIS	Saint Kitts and Nevis	\N	\N	2025-06-03 14:58:25.144+00	2025-06-03 14:58:25.144+00	\N
lc	lca	662	SAINT LUCIA	Saint Lucia	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
mf	maf	663	SAINT MARTIN (FRENCH PART)	Saint Martin (French part)	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
pm	spm	666	SAINT PIERRE AND MIQUELON	Saint Pierre and Miquelon	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
vc	vct	670	SAINT VINCENT AND THE GRENADINES	Saint Vincent and the Grenadines	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
ws	wsm	882	SAMOA	Samoa	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
sm	smr	674	SAN MARINO	San Marino	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
st	stp	678	SAO TOME AND PRINCIPE	Sao Tome and Principe	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
sa	sau	682	SAUDI ARABIA	Saudi Arabia	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
sn	sen	686	SENEGAL	Senegal	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
rs	srb	688	SERBIA	Serbia	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
sc	syc	690	SEYCHELLES	Seychelles	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
sl	sle	694	SIERRA LEONE	Sierra Leone	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
sg	sgp	702	SINGAPORE	Singapore	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
sx	sxm	534	SINT MAARTEN	Sint Maarten	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
sk	svk	703	SLOVAKIA	Slovakia	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
si	svn	705	SLOVENIA	Slovenia	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
sb	slb	090	SOLOMON ISLANDS	Solomon Islands	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
so	som	706	SOMALIA	Somalia	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
za	zaf	710	SOUTH AFRICA	South Africa	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
gs	sgs	239	SOUTH GEORGIA AND THE SOUTH SANDWICH ISLANDS	South Georgia and the South Sandwich Islands	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
ss	ssd	728	SOUTH SUDAN	South Sudan	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
lk	lka	144	SRI LANKA	Sri Lanka	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
sd	sdn	729	SUDAN	Sudan	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
sr	sur	740	SURINAME	Suriname	\N	\N	2025-06-03 14:58:25.145+00	2025-06-03 14:58:25.145+00	\N
sj	sjm	744	SVALBARD AND JAN MAYEN	Svalbard and Jan Mayen	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
sz	swz	748	SWAZILAND	Swaziland	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
ch	che	756	SWITZERLAND	Switzerland	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
sy	syr	760	SYRIAN ARAB REPUBLIC	Syrian Arab Republic	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
tw	twn	158	TAIWAN, PROVINCE OF CHINA	Taiwan, Province of China	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
tj	tjk	762	TAJIKISTAN	Tajikistan	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
tz	tza	834	TANZANIA, UNITED REPUBLIC OF	Tanzania, United Republic of	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
th	tha	764	THAILAND	Thailand	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
tl	tls	626	TIMOR LESTE	Timor Leste	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
tg	tgo	768	TOGO	Togo	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
tk	tkl	772	TOKELAU	Tokelau	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
to	ton	776	TONGA	Tonga	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
tt	tto	780	TRINIDAD AND TOBAGO	Trinidad and Tobago	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
tn	tun	788	TUNISIA	Tunisia	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
tr	tur	792	TURKEY	Turkey	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
tm	tkm	795	TURKMENISTAN	Turkmenistan	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
tc	tca	796	TURKS AND CAICOS ISLANDS	Turks and Caicos Islands	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
tv	tuv	798	TUVALU	Tuvalu	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
ug	uga	800	UGANDA	Uganda	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
ua	ukr	804	UKRAINE	Ukraine	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
ae	are	784	UNITED ARAB EMIRATES	United Arab Emirates	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
us	usa	840	UNITED STATES	United States	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
um	umi	581	UNITED STATES MINOR OUTLYING ISLANDS	United States Minor Outlying Islands	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
uy	ury	858	URUGUAY	Uruguay	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
uz	uzb	860	UZBEKISTAN	Uzbekistan	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
vu	vut	548	VANUATU	Vanuatu	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
ve	ven	862	VENEZUELA	Venezuela	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
vn	vnm	704	VIET NAM	Viet Nam	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
vg	vgb	092	VIRGIN ISLANDS, BRITISH	Virgin Islands, British	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
vi	vir	850	VIRGIN ISLANDS, U.S.	Virgin Islands, U.S.	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
wf	wlf	876	WALLIS AND FUTUNA	Wallis and Futuna	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
eh	esh	732	WESTERN SAHARA	Western Sahara	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
ye	yem	887	YEMEN	Yemen	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
zm	zmb	894	ZAMBIA	Zambia	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
zw	zwe	716	ZIMBABWE	Zimbabwe	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.146+00	\N
ax	ala	248	ÅLAND ISLANDS	Åland Islands	\N	\N	2025-06-03 14:58:25.146+00	2025-06-03 14:58:25.147+00	\N
dk	dnk	208	DENMARK	Denmark	reg_01JWV4TS6156VBKQ8GPVZ8ZH5M	\N	2025-06-03 14:58:25.139+00	2025-06-03 19:18:33.5+00	\N
fr	fra	250	FRANCE	France	reg_01JWV4TS6156VBKQ8GPVZ8ZH5M	\N	2025-06-03 14:58:25.14+00	2025-06-03 19:18:33.501+00	\N
de	deu	276	GERMANY	Germany	reg_01JWV4TS6156VBKQ8GPVZ8ZH5M	\N	2025-06-03 14:58:25.14+00	2025-06-03 19:18:33.5+00	\N
it	ita	380	ITALY	Italy	reg_01JWV4TS6156VBKQ8GPVZ8ZH5M	\N	2025-06-03 14:58:25.141+00	2025-06-03 19:18:33.501+00	\N
es	esp	724	SPAIN	Spain	reg_01JWV4TS6156VBKQ8GPVZ8ZH5M	\N	2025-06-03 14:58:25.145+00	2025-06-03 19:18:33.501+00	\N
se	swe	752	SWEDEN	Sweden	reg_01JWV4TS6156VBKQ8GPVZ8ZH5M	\N	2025-06-03 14:58:25.146+00	2025-06-03 19:18:33.501+00	\N
gb	gbr	826	UNITED KINGDOM	United Kingdom	reg_01JWV4TS6156VBKQ8GPVZ8ZH5M	\N	2025-06-03 14:58:25.146+00	2025-06-03 19:18:33.501+00	\N
\.


--
-- Data for Name: region_payment_provider; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.region_payment_provider (region_id, payment_provider_id, id, created_at, updated_at, deleted_at) FROM stdin;
reg_01JWVM9M78A5HRX4X16T42PNW3	pp_system_default	regpp_01JWVM9M8THDBHF2SHEVC89W1J	2025-06-03 19:29:06.368025+00	2025-06-03 19:29:06.368025+00	\N
reg_01JWV4TS6156VBKQ8GPVZ8ZH5M	pp_system_default	regpp_01JWV4TS7TS5QK7RWQ5JK5ZSNV	2025-06-03 14:58:51.257776+00	2025-06-03 19:30:22.427+00	2025-06-03 19:30:22.426+00
\.


--
-- Data for Name: reservation_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.reservation_item (id, created_at, updated_at, deleted_at, line_item_id, location_id, quantity, external_id, description, created_by, metadata, inventory_item_id, allow_backorder, raw_quantity) FROM stdin;
\.


--
-- Data for Name: return; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.return (id, order_id, claim_id, exchange_id, order_version, display_id, status, no_notification, refund_amount, raw_refund_amount, metadata, created_at, updated_at, deleted_at, received_at, canceled_at, location_id, requested_at, created_by) FROM stdin;
\.


--
-- Data for Name: return_fulfillment; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.return_fulfillment (return_id, fulfillment_id, id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: return_item; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.return_item (id, return_id, reason_id, item_id, quantity, raw_quantity, received_quantity, raw_received_quantity, note, metadata, created_at, updated_at, deleted_at, damaged_quantity, raw_damaged_quantity) FROM stdin;
\.


--
-- Data for Name: return_reason; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.return_reason (id, value, label, description, metadata, parent_return_reason_id, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: sales_channel; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.sales_channel (id, name, description, is_disabled, metadata, created_at, updated_at, deleted_at) FROM stdin;
sc_01JWV4TGEKY1KA8QV18NEZMZQB	Default Sales Channel	Created by Medusa	f	\N	2025-06-03 14:58:42.259+00	2025-06-03 14:58:42.259+00	\N
sc_01JWXEQDAP899W2GYVTB514JZJ	My Mobile Sales Channel	Used only for smartphones	f	\N	2025-06-04 12:30:15.382+00	2025-06-04 12:30:15.382+00	\N
\.


--
-- Data for Name: sales_channel_stock_location; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.sales_channel_stock_location (sales_channel_id, stock_location_id, id, created_at, updated_at, deleted_at) FROM stdin;
sc_01JWV4TGEKY1KA8QV18NEZMZQB	sloc_01JWVMP9KWJVHVQF0MTF41P220	scloc_01JWVN3JV7WWSWET0YJNT31K09	2025-06-03 19:43:17.04975+00	2025-06-03 19:43:17.04975+00	\N
sc_01JWV4TGEKY1KA8QV18NEZMZQB	sloc_01JWV4TS8Z0YGJJXBRBS066025	scloc_01JWV4TSFS6S6VQSEXQ9T44ZFT	2025-06-03 14:58:51.513502+00	2025-06-03 20:13:40.451+00	2025-06-03 20:13:40.451+00
\.


--
-- Data for Name: script_migrations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.script_migrations (id, script_name, created_at, finished_at) FROM stdin;
1	migrate-product-shipping-profile.js	2025-06-03 14:58:31.435433+00	2025-06-03 14:58:31.556333+00
2	migrate-tax-region-provider.js	2025-06-03 14:58:31.60877+00	2025-06-03 14:58:31.682709+00
\.


--
-- Data for Name: service_zone; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.service_zone (id, name, metadata, fulfillment_set_id, created_at, updated_at, deleted_at) FROM stdin;
serzo_01JWVMVTMNMEXQHRXQWBGPHDHG	Bengaluru	\N	fuset_01JWVMTJFN16Q9Y4CKRYJV926R	2025-06-03 19:39:02.679+00	2025-06-03 19:39:02.679+00	\N
serzo_01JWVN170ADNFHAXT3PQYG9KVJ	Urban Bengaluru	\N	fuset_01JWVMZPX01VYK7R5AKY56DEDN	2025-06-03 19:41:59.179+00	2025-06-03 19:41:59.179+00	\N
serzo_01JWV4TSA4AF9R18NA65CNX73G	Europe	\N	fuset_01JWV4TSA4EVE1EQTQ504WNK3E	2025-06-03 14:58:51.333+00	2025-06-03 20:13:01.915+00	2025-06-03 20:13:01.903+00
\.


--
-- Data for Name: shipping_option; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.shipping_option (id, name, price_type, service_zone_id, shipping_profile_id, provider_id, data, metadata, shipping_option_type_id, created_at, updated_at, deleted_at) FROM stdin;
so_01JWVN8XFV1WRFR6BM2YDH1Q7K	Basic	flat	serzo_01JWVMVTMNMEXQHRXQWBGPHDHG	sp_01JWV4T5ZCH7VEWA4G6H6RY2AB	manual_manual	{"id": "manual-fulfillment"}	\N	sotype_01JWVN8XFS4SZ0H3XDWCHRFGDN	2025-06-03 19:46:11.58+00	2025-06-03 19:46:11.58+00	\N
so_01JWVN9SFQDYTA341XMTMBCEMW	Fast	flat	serzo_01JWVMVTMNMEXQHRXQWBGPHDHG	sp_01JWV4T5ZCH7VEWA4G6H6RY2AB	manual_manual	{"id": "manual-fulfillment"}	\N	sotype_01JWVN9SFN6TF5J74SBSTM7RYQ	2025-06-03 19:46:40.248+00	2025-06-03 19:46:40.248+00	\N
so_01JWVNAM6FBND1E466TKB1K0XF	Bengaluru	flat	serzo_01JWVN170ADNFHAXT3PQYG9KVJ	sp_01JWV4T5ZCH7VEWA4G6H6RY2AB	manual_manual	{"id": "manual-fulfillment"}	\N	sotype_01JWVNAM6E0BNAEJH72Q6GPG9M	2025-06-03 19:47:07.599+00	2025-06-03 19:47:07.599+00	\N
so_01JWV4TSCW6548944272DWHXJ7	Standard Shipping	flat	serzo_01JWV4TSA4AF9R18NA65CNX73G	sp_01JWV4T5ZCH7VEWA4G6H6RY2AB	manual_manual	\N	\N	sotype_01JWV4TSCSCHX2K773N3QJSE1T	2025-06-03 14:58:51.424+00	2025-06-03 20:13:01.929+00	2025-06-03 20:13:01.903+00
so_01JWV4TSCZ03FY641726VDRC5C	Express Shipping	flat	serzo_01JWV4TSA4AF9R18NA65CNX73G	sp_01JWV4T5ZCH7VEWA4G6H6RY2AB	manual_manual	\N	\N	sotype_01JWV4TSCXX4ZANXNES1WYQA6V	2025-06-03 14:58:51.425+00	2025-06-03 20:13:01.929+00	2025-06-03 20:13:01.903+00
\.


--
-- Data for Name: shipping_option_price_set; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.shipping_option_price_set (shipping_option_id, price_set_id, id, created_at, updated_at, deleted_at) FROM stdin;
so_01JWV4TSCW6548944272DWHXJ7	pset_01JWV4TSE0YMGN2A04TDE4V9HG	sops_01JWV4TSFA470MV31ZPEFEFFHK	2025-06-03 14:58:51.498797+00	2025-06-03 14:58:51.498797+00	\N
so_01JWV4TSCZ03FY641726VDRC5C	pset_01JWV4TSE1FTAJEQQCS29GREHP	sops_01JWV4TSFBH18CZE66V4ZQTFT0	2025-06-03 14:58:51.498797+00	2025-06-03 14:58:51.498797+00	\N
so_01JWVN8XFV1WRFR6BM2YDH1Q7K	pset_01JWVN8XHBJT827ZHBFNGNV927	sops_01JWVN8XK81QEA949X8GWKDNNP	2025-06-03 19:46:11.634512+00	2025-06-03 19:46:11.634512+00	\N
so_01JWVN9SFQDYTA341XMTMBCEMW	pset_01JWVN9SHB89R7F0CCF69X40YG	sops_01JWVN9SJJ5FWMJK5W2VGGHMFB	2025-06-03 19:46:40.434563+00	2025-06-03 19:46:40.434563+00	\N
so_01JWVNAM6FBND1E466TKB1K0XF	pset_01JWVNAM85QFKXRF5F9CF4Z85Y	sops_01JWVNAM9FPWBJTS1880DRZ844	2025-06-03 19:47:07.840135+00	2025-06-03 19:47:07.840135+00	\N
\.


--
-- Data for Name: shipping_option_rule; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.shipping_option_rule (id, attribute, operator, value, shipping_option_id, created_at, updated_at, deleted_at) FROM stdin;
sorul_01JWVN8XFTKKZ46WWBGBM7JJDR	is_return	eq	"false"	so_01JWVN8XFV1WRFR6BM2YDH1Q7K	2025-06-03 19:46:11.58+00	2025-06-03 19:46:11.58+00	\N
sorul_01JWVN8XFTC5EWPTS7QAD30H0F	enabled_in_store	eq	"true"	so_01JWVN8XFV1WRFR6BM2YDH1Q7K	2025-06-03 19:46:11.58+00	2025-06-03 19:46:11.58+00	\N
sorul_01JWVN9SFPAEV1QYBSF7XY6S9V	is_return	eq	"false"	so_01JWVN9SFQDYTA341XMTMBCEMW	2025-06-03 19:46:40.248+00	2025-06-03 19:46:40.248+00	\N
sorul_01JWVN9SFP5HKGX644TM35V92T	enabled_in_store	eq	"true"	so_01JWVN9SFQDYTA341XMTMBCEMW	2025-06-03 19:46:40.248+00	2025-06-03 19:46:40.248+00	\N
sorul_01JWVNAM6FKS1W6KCAJCHD01N3	is_return	eq	"false"	so_01JWVNAM6FBND1E466TKB1K0XF	2025-06-03 19:47:07.599+00	2025-06-03 19:47:07.599+00	\N
sorul_01JWVNAM6F5WZ975VK5BN9J2JJ	enabled_in_store	eq	"true"	so_01JWVNAM6FBND1E466TKB1K0XF	2025-06-03 19:47:07.599+00	2025-06-03 19:47:07.599+00	\N
sorul_01JWV4TSCTE54HTQ5EFCR8QVAQ	enabled_in_store	eq	"true"	so_01JWV4TSCW6548944272DWHXJ7	2025-06-03 14:58:51.425+00	2025-06-03 20:13:01.95+00	2025-06-03 20:13:01.903+00
sorul_01JWV4TSCTXSZKBCFHJ70R2WJN	is_return	eq	"false"	so_01JWV4TSCW6548944272DWHXJ7	2025-06-03 14:58:51.425+00	2025-06-03 20:13:01.95+00	2025-06-03 20:13:01.903+00
sorul_01JWV4TSCY2RAWJ0XNBYKKFW5H	enabled_in_store	eq	"true"	so_01JWV4TSCZ03FY641726VDRC5C	2025-06-03 14:58:51.425+00	2025-06-03 20:13:01.949+00	2025-06-03 20:13:01.903+00
sorul_01JWV4TSCYS9HNQ7ERMJ7AWX7H	is_return	eq	"false"	so_01JWV4TSCZ03FY641726VDRC5C	2025-06-03 14:58:51.425+00	2025-06-03 20:13:01.949+00	2025-06-03 20:13:01.903+00
\.


--
-- Data for Name: shipping_option_type; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.shipping_option_type (id, label, description, code, created_at, updated_at, deleted_at) FROM stdin;
sotype_01JWVN8XFS4SZ0H3XDWCHRFGDN	Type label	Type description	type-code	2025-06-03 19:46:11.58+00	2025-06-03 19:46:11.58+00	\N
sotype_01JWVN9SFN6TF5J74SBSTM7RYQ	Type label	Type description	type-code	2025-06-03 19:46:40.248+00	2025-06-03 19:46:40.248+00	\N
sotype_01JWVNAM6E0BNAEJH72Q6GPG9M	Type label	Type description	type-code	2025-06-03 19:47:07.599+00	2025-06-03 19:47:07.599+00	\N
sotype_01JWV4TSCSCHX2K773N3QJSE1T	Standard	Ship in 2-3 days.	standard	2025-06-03 14:58:51.424+00	2025-06-03 20:13:01.95+00	2025-06-03 20:13:01.903+00
sotype_01JWV4TSCXX4ZANXNES1WYQA6V	Express	Ship in 24 hours.	express	2025-06-03 14:58:51.425+00	2025-06-03 20:13:01.949+00	2025-06-03 20:13:01.903+00
\.


--
-- Data for Name: shipping_profile; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.shipping_profile (id, name, type, metadata, created_at, updated_at, deleted_at) FROM stdin;
sp_01JWV4T5ZCH7VEWA4G6H6RY2AB	Default Shipping Profile	default	\N	2025-06-03 14:58:31.538+00	2025-06-03 14:58:31.538+00	\N
\.


--
-- Data for Name: stock_location; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.stock_location (id, created_at, updated_at, deleted_at, name, address_id, metadata) FROM stdin;
sloc_01JWVMP9KWJVHVQF0MTF41P220	2025-06-03 19:36:01.404+00	2025-06-03 19:36:01.404+00	\N	Suvarnika Warehouse	laddr_01JWVMP9KWJXZ1SB9DJMHP2SFD	\N
sloc_01JWV4TS8Z0YGJJXBRBS066025	2025-06-03 14:58:51.296+00	2025-06-03 20:13:40.425+00	2025-06-03 20:13:40.424+00	European Warehouse	laddr_01JWV4TS8ZFDDAFEGZM4H3FT7W	\N
\.


--
-- Data for Name: stock_location_address; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.stock_location_address (id, created_at, updated_at, deleted_at, address_1, address_2, company, city, country_code, phone, province, postal_code, metadata) FROM stdin;
laddr_01JWVMP9KWJXZ1SB9DJMHP2SFD	2025-06-03 19:36:01.404+00	2025-06-03 19:36:01.404+00	\N	S.G. Palya, Taverkere, Kormangala			Bengaluru	in		Karnataka		\N
laddr_01JWV4TS8ZFDDAFEGZM4H3FT7W	2025-06-03 14:58:51.295+00	2025-06-03 20:13:40.435+00	2025-06-03 20:13:40.424+00		\N	\N	Copenhagen	DK	\N	\N	\N	\N
\.


--
-- Data for Name: store; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.store (id, name, default_sales_channel_id, default_region_id, default_location_id, metadata, created_at, updated_at, deleted_at) FROM stdin;
store_01JWV4TGG7HJCGZXZSC9QTPXFC	Medusa Store	sc_01JWV4TGEKY1KA8QV18NEZMZQB	reg_01JWVM9M78A5HRX4X16T42PNW3	sloc_01JWVMP9KWJVHVQF0MTF41P220	\N	2025-06-03 14:58:42.306705+00	2025-06-03 14:58:42.306705+00	\N
\.


--
-- Data for Name: store_currency; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.store_currency (id, currency_code, is_default, store_id, created_at, updated_at, deleted_at) FROM stdin;
stocur_01JWXE5RW40590AWK90XFKXDSV	inr	t	store_01JWV4TGG7HJCGZXZSC9QTPXFC	2025-06-04 12:20:36.638239+00	2025-06-04 12:20:36.638239+00	\N
\.


--
-- Data for Name: tax_provider; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tax_provider (id, is_enabled, created_at, updated_at, deleted_at) FROM stdin;
tp_system	t	2025-06-03 14:58:25.62+00	2025-06-03 14:58:25.621+00	\N
\.


--
-- Data for Name: tax_rate; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tax_rate (id, rate, code, name, is_default, is_combinable, tax_region_id, metadata, created_at, updated_at, created_by, deleted_at) FROM stdin;
\.


--
-- Data for Name: tax_rate_rule; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tax_rate_rule (id, tax_rate_id, reference_id, reference, metadata, created_at, updated_at, created_by, deleted_at) FROM stdin;
\.


--
-- Data for Name: tax_region; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tax_region (id, provider_id, country_code, province_code, parent_id, metadata, created_at, updated_at, created_by, deleted_at) FROM stdin;
txreg_01JWVKJ9J2Q698AVA3A8DAF1SH	tp_system	in	\N	\N	\N	2025-06-03 19:16:21.698+00	2025-06-03 19:18:43.688+00	user_01JWV57Q1RWWV4BFY71HGCNCK6	2025-06-03 19:18:43.661+00
txreg_01JWVMAGNAZBB6SPZQ9K3VTKJ2	tp_system	in	\N	\N	\N	2025-06-03 19:29:35.402+00	2025-06-03 19:29:35.402+00	user_01JWV57Q1RWWV4BFY71HGCNCK6	\N
txreg_01JWV4TS8BKHTFPZXAADZM2RYJ	tp_system	de	\N	\N	\N	2025-06-03 14:58:51.277+00	2025-06-03 19:29:43.539+00	\N	2025-06-03 19:29:43.538+00
txreg_01JWV4TS8CVX65EGKGS8272SES	tp_system	dk	\N	\N	\N	2025-06-03 14:58:51.277+00	2025-06-03 19:29:53.722+00	\N	2025-06-03 19:29:53.722+00
txreg_01JWV4TS8CKWJ2H3KY812FB9Q1	tp_system	es	\N	\N	\N	2025-06-03 14:58:51.277+00	2025-06-03 19:29:56.828+00	\N	2025-06-03 19:29:56.828+00
txreg_01JWV4TS8CKC5QADC1W86KQF5W	tp_system	fr	\N	\N	\N	2025-06-03 14:58:51.277+00	2025-06-03 19:30:00.751+00	\N	2025-06-03 19:30:00.751+00
txreg_01JWV4TS8B9A4J65BYH9NPYSVY	tp_system	gb	\N	\N	\N	2025-06-03 14:58:51.277+00	2025-06-03 19:30:04.389+00	\N	2025-06-03 19:30:04.389+00
txreg_01JWV4TS8CRHW51VPBFV73CB9W	tp_system	it	\N	\N	\N	2025-06-03 14:58:51.277+00	2025-06-03 19:30:07.889+00	\N	2025-06-03 19:30:07.889+00
txreg_01JWV4TS8CGP90WMPDZ2CH53CZ	tp_system	se	\N	\N	\N	2025-06-03 14:58:51.277+00	2025-06-03 19:30:11.286+00	\N	2025-06-03 19:30:11.285+00
\.


--
-- Data for Name: user; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public."user" (id, first_name, last_name, email, avatar_url, metadata, created_at, updated_at, deleted_at) FROM stdin;
user_01JWV57Q1RWWV4BFY71HGCNCK6	Rohit	Tank	rohittank1226@gmail.com	\N	\N	2025-06-03 15:05:55+00	2025-06-03 15:05:55+00	\N
\.


--
-- Data for Name: workflow_execution; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.workflow_execution (id, workflow_id, transaction_id, execution, context, state, created_at, updated_at, deleted_at, retention_time, run_id) FROM stdin;
\.


--
-- Name: link_module_migrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.link_module_migrations_id_seq', 18, true);


--
-- Name: mikro_orm_migrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.mikro_orm_migrations_id_seq', 107, true);


--
-- Name: order_change_action_ordering_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.order_change_action_ordering_seq', 1, false);


--
-- Name: order_claim_display_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.order_claim_display_id_seq', 1, false);


--
-- Name: order_display_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.order_display_id_seq', 1, false);


--
-- Name: order_exchange_display_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.order_exchange_display_id_seq', 1, false);


--
-- Name: return_display_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.return_display_id_seq', 1, false);


--
-- Name: script_migrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.script_migrations_id_seq', 2, true);


--
-- Name: account_holder account_holder_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.account_holder
    ADD CONSTRAINT account_holder_pkey PRIMARY KEY (id);


--
-- Name: api_key api_key_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.api_key
    ADD CONSTRAINT api_key_pkey PRIMARY KEY (id);


--
-- Name: application_method_buy_rules application_method_buy_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.application_method_buy_rules
    ADD CONSTRAINT application_method_buy_rules_pkey PRIMARY KEY (application_method_id, promotion_rule_id);


--
-- Name: application_method_target_rules application_method_target_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.application_method_target_rules
    ADD CONSTRAINT application_method_target_rules_pkey PRIMARY KEY (application_method_id, promotion_rule_id);


--
-- Name: auth_identity auth_identity_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.auth_identity
    ADD CONSTRAINT auth_identity_pkey PRIMARY KEY (id);


--
-- Name: capture capture_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.capture
    ADD CONSTRAINT capture_pkey PRIMARY KEY (id);


--
-- Name: cart_address cart_address_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_address
    ADD CONSTRAINT cart_address_pkey PRIMARY KEY (id);


--
-- Name: cart_line_item_adjustment cart_line_item_adjustment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_line_item_adjustment
    ADD CONSTRAINT cart_line_item_adjustment_pkey PRIMARY KEY (id);


--
-- Name: cart_line_item cart_line_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_line_item
    ADD CONSTRAINT cart_line_item_pkey PRIMARY KEY (id);


--
-- Name: cart_line_item_tax_line cart_line_item_tax_line_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_line_item_tax_line
    ADD CONSTRAINT cart_line_item_tax_line_pkey PRIMARY KEY (id);


--
-- Name: cart_payment_collection cart_payment_collection_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_payment_collection
    ADD CONSTRAINT cart_payment_collection_pkey PRIMARY KEY (cart_id, payment_collection_id);


--
-- Name: cart cart_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart
    ADD CONSTRAINT cart_pkey PRIMARY KEY (id);


--
-- Name: cart_promotion cart_promotion_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_promotion
    ADD CONSTRAINT cart_promotion_pkey PRIMARY KEY (cart_id, promotion_id);


--
-- Name: cart_shipping_method_adjustment cart_shipping_method_adjustment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_shipping_method_adjustment
    ADD CONSTRAINT cart_shipping_method_adjustment_pkey PRIMARY KEY (id);


--
-- Name: cart_shipping_method cart_shipping_method_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_shipping_method
    ADD CONSTRAINT cart_shipping_method_pkey PRIMARY KEY (id);


--
-- Name: cart_shipping_method_tax_line cart_shipping_method_tax_line_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_shipping_method_tax_line
    ADD CONSTRAINT cart_shipping_method_tax_line_pkey PRIMARY KEY (id);


--
-- Name: credit_line credit_line_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.credit_line
    ADD CONSTRAINT credit_line_pkey PRIMARY KEY (id);


--
-- Name: currency currency_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.currency
    ADD CONSTRAINT currency_pkey PRIMARY KEY (code);


--
-- Name: customer_account_holder customer_account_holder_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_account_holder
    ADD CONSTRAINT customer_account_holder_pkey PRIMARY KEY (customer_id, account_holder_id);


--
-- Name: customer_address customer_address_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_address
    ADD CONSTRAINT customer_address_pkey PRIMARY KEY (id);


--
-- Name: customer_group_customer customer_group_customer_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_group_customer
    ADD CONSTRAINT customer_group_customer_pkey PRIMARY KEY (id);


--
-- Name: customer_group customer_group_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_group
    ADD CONSTRAINT customer_group_pkey PRIMARY KEY (id);


--
-- Name: customer customer_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT customer_pkey PRIMARY KEY (id);


--
-- Name: fulfillment_address fulfillment_address_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment_address
    ADD CONSTRAINT fulfillment_address_pkey PRIMARY KEY (id);


--
-- Name: fulfillment_item fulfillment_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment_item
    ADD CONSTRAINT fulfillment_item_pkey PRIMARY KEY (id);


--
-- Name: fulfillment_label fulfillment_label_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment_label
    ADD CONSTRAINT fulfillment_label_pkey PRIMARY KEY (id);


--
-- Name: fulfillment fulfillment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment
    ADD CONSTRAINT fulfillment_pkey PRIMARY KEY (id);


--
-- Name: fulfillment_provider fulfillment_provider_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment_provider
    ADD CONSTRAINT fulfillment_provider_pkey PRIMARY KEY (id);


--
-- Name: fulfillment_set fulfillment_set_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment_set
    ADD CONSTRAINT fulfillment_set_pkey PRIMARY KEY (id);


--
-- Name: geo_zone geo_zone_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.geo_zone
    ADD CONSTRAINT geo_zone_pkey PRIMARY KEY (id);


--
-- Name: image image_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.image
    ADD CONSTRAINT image_pkey PRIMARY KEY (id);


--
-- Name: inventory_item inventory_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventory_item
    ADD CONSTRAINT inventory_item_pkey PRIMARY KEY (id);


--
-- Name: inventory_level inventory_level_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventory_level
    ADD CONSTRAINT inventory_level_pkey PRIMARY KEY (id);


--
-- Name: invite invite_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.invite
    ADD CONSTRAINT invite_pkey PRIMARY KEY (id);


--
-- Name: link_module_migrations link_module_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.link_module_migrations
    ADD CONSTRAINT link_module_migrations_pkey PRIMARY KEY (id);


--
-- Name: link_module_migrations link_module_migrations_table_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.link_module_migrations
    ADD CONSTRAINT link_module_migrations_table_name_key UNIQUE (table_name);


--
-- Name: location_fulfillment_provider location_fulfillment_provider_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.location_fulfillment_provider
    ADD CONSTRAINT location_fulfillment_provider_pkey PRIMARY KEY (stock_location_id, fulfillment_provider_id);


--
-- Name: location_fulfillment_set location_fulfillment_set_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.location_fulfillment_set
    ADD CONSTRAINT location_fulfillment_set_pkey PRIMARY KEY (stock_location_id, fulfillment_set_id);


--
-- Name: mikro_orm_migrations mikro_orm_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mikro_orm_migrations
    ADD CONSTRAINT mikro_orm_migrations_pkey PRIMARY KEY (id);


--
-- Name: notification notification_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notification
    ADD CONSTRAINT notification_pkey PRIMARY KEY (id);


--
-- Name: notification_provider notification_provider_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notification_provider
    ADD CONSTRAINT notification_provider_pkey PRIMARY KEY (id);


--
-- Name: order_address order_address_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_address
    ADD CONSTRAINT order_address_pkey PRIMARY KEY (id);


--
-- Name: order_cart order_cart_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_cart
    ADD CONSTRAINT order_cart_pkey PRIMARY KEY (order_id, cart_id);


--
-- Name: order_change_action order_change_action_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_change_action
    ADD CONSTRAINT order_change_action_pkey PRIMARY KEY (id);


--
-- Name: order_change order_change_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_change
    ADD CONSTRAINT order_change_pkey PRIMARY KEY (id);


--
-- Name: order_claim_item_image order_claim_item_image_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_claim_item_image
    ADD CONSTRAINT order_claim_item_image_pkey PRIMARY KEY (id);


--
-- Name: order_claim_item order_claim_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_claim_item
    ADD CONSTRAINT order_claim_item_pkey PRIMARY KEY (id);


--
-- Name: order_claim order_claim_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_claim
    ADD CONSTRAINT order_claim_pkey PRIMARY KEY (id);


--
-- Name: order_credit_line order_credit_line_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_credit_line
    ADD CONSTRAINT order_credit_line_pkey PRIMARY KEY (id);


--
-- Name: order_exchange_item order_exchange_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_exchange_item
    ADD CONSTRAINT order_exchange_item_pkey PRIMARY KEY (id);


--
-- Name: order_exchange order_exchange_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_exchange
    ADD CONSTRAINT order_exchange_pkey PRIMARY KEY (id);


--
-- Name: order_fulfillment order_fulfillment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_fulfillment
    ADD CONSTRAINT order_fulfillment_pkey PRIMARY KEY (order_id, fulfillment_id);


--
-- Name: order_item order_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT order_item_pkey PRIMARY KEY (id);


--
-- Name: order_line_item_adjustment order_line_item_adjustment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_line_item_adjustment
    ADD CONSTRAINT order_line_item_adjustment_pkey PRIMARY KEY (id);


--
-- Name: order_line_item order_line_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_line_item
    ADD CONSTRAINT order_line_item_pkey PRIMARY KEY (id);


--
-- Name: order_line_item_tax_line order_line_item_tax_line_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_line_item_tax_line
    ADD CONSTRAINT order_line_item_tax_line_pkey PRIMARY KEY (id);


--
-- Name: order_payment_collection order_payment_collection_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_payment_collection
    ADD CONSTRAINT order_payment_collection_pkey PRIMARY KEY (order_id, payment_collection_id);


--
-- Name: order order_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."order"
    ADD CONSTRAINT order_pkey PRIMARY KEY (id);


--
-- Name: order_promotion order_promotion_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_promotion
    ADD CONSTRAINT order_promotion_pkey PRIMARY KEY (order_id, promotion_id);


--
-- Name: order_shipping_method_adjustment order_shipping_method_adjustment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_shipping_method_adjustment
    ADD CONSTRAINT order_shipping_method_adjustment_pkey PRIMARY KEY (id);


--
-- Name: order_shipping_method order_shipping_method_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_shipping_method
    ADD CONSTRAINT order_shipping_method_pkey PRIMARY KEY (id);


--
-- Name: order_shipping_method_tax_line order_shipping_method_tax_line_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_shipping_method_tax_line
    ADD CONSTRAINT order_shipping_method_tax_line_pkey PRIMARY KEY (id);


--
-- Name: order_shipping order_shipping_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_shipping
    ADD CONSTRAINT order_shipping_pkey PRIMARY KEY (id);


--
-- Name: order_summary order_summary_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_summary
    ADD CONSTRAINT order_summary_pkey PRIMARY KEY (id);


--
-- Name: order_transaction order_transaction_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_transaction
    ADD CONSTRAINT order_transaction_pkey PRIMARY KEY (id);


--
-- Name: payment_collection_payment_providers payment_collection_payment_providers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_collection_payment_providers
    ADD CONSTRAINT payment_collection_payment_providers_pkey PRIMARY KEY (payment_collection_id, payment_provider_id);


--
-- Name: payment_collection payment_collection_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_collection
    ADD CONSTRAINT payment_collection_pkey PRIMARY KEY (id);


--
-- Name: payment payment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment
    ADD CONSTRAINT payment_pkey PRIMARY KEY (id);


--
-- Name: payment_provider payment_provider_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_provider
    ADD CONSTRAINT payment_provider_pkey PRIMARY KEY (id);


--
-- Name: payment_session payment_session_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_session
    ADD CONSTRAINT payment_session_pkey PRIMARY KEY (id);


--
-- Name: price_list price_list_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_list
    ADD CONSTRAINT price_list_pkey PRIMARY KEY (id);


--
-- Name: price_list_rule price_list_rule_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_list_rule
    ADD CONSTRAINT price_list_rule_pkey PRIMARY KEY (id);


--
-- Name: price price_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price
    ADD CONSTRAINT price_pkey PRIMARY KEY (id);


--
-- Name: price_preference price_preference_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_preference
    ADD CONSTRAINT price_preference_pkey PRIMARY KEY (id);


--
-- Name: price_rule price_rule_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_rule
    ADD CONSTRAINT price_rule_pkey PRIMARY KEY (id);


--
-- Name: price_set price_set_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_set
    ADD CONSTRAINT price_set_pkey PRIMARY KEY (id);


--
-- Name: product_category product_category_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_category
    ADD CONSTRAINT product_category_pkey PRIMARY KEY (id);


--
-- Name: product_category_product product_category_product_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_category_product
    ADD CONSTRAINT product_category_product_pkey PRIMARY KEY (product_id, product_category_id);


--
-- Name: product_collection product_collection_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_collection
    ADD CONSTRAINT product_collection_pkey PRIMARY KEY (id);


--
-- Name: product_option product_option_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_option
    ADD CONSTRAINT product_option_pkey PRIMARY KEY (id);


--
-- Name: product_option_value product_option_value_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_option_value
    ADD CONSTRAINT product_option_value_pkey PRIMARY KEY (id);


--
-- Name: product product_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_pkey PRIMARY KEY (id);


--
-- Name: product_sales_channel product_sales_channel_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_sales_channel
    ADD CONSTRAINT product_sales_channel_pkey PRIMARY KEY (product_id, sales_channel_id);


--
-- Name: product_shipping_profile product_shipping_profile_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_shipping_profile
    ADD CONSTRAINT product_shipping_profile_pkey PRIMARY KEY (product_id, shipping_profile_id);


--
-- Name: product_tag product_tag_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_tag
    ADD CONSTRAINT product_tag_pkey PRIMARY KEY (id);


--
-- Name: product_tags product_tags_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_tags
    ADD CONSTRAINT product_tags_pkey PRIMARY KEY (product_id, product_tag_id);


--
-- Name: product_type product_type_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_type
    ADD CONSTRAINT product_type_pkey PRIMARY KEY (id);


--
-- Name: product_variant_inventory_item product_variant_inventory_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_variant_inventory_item
    ADD CONSTRAINT product_variant_inventory_item_pkey PRIMARY KEY (variant_id, inventory_item_id);


--
-- Name: product_variant_option product_variant_option_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_variant_option
    ADD CONSTRAINT product_variant_option_pkey PRIMARY KEY (variant_id, option_value_id);


--
-- Name: product_variant product_variant_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_variant
    ADD CONSTRAINT product_variant_pkey PRIMARY KEY (id);


--
-- Name: product_variant_price_set product_variant_price_set_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_variant_price_set
    ADD CONSTRAINT product_variant_price_set_pkey PRIMARY KEY (variant_id, price_set_id);


--
-- Name: promotion_application_method promotion_application_method_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_application_method
    ADD CONSTRAINT promotion_application_method_pkey PRIMARY KEY (id);


--
-- Name: promotion_campaign_budget promotion_campaign_budget_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_campaign_budget
    ADD CONSTRAINT promotion_campaign_budget_pkey PRIMARY KEY (id);


--
-- Name: promotion_campaign promotion_campaign_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_campaign
    ADD CONSTRAINT promotion_campaign_pkey PRIMARY KEY (id);


--
-- Name: promotion promotion_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion
    ADD CONSTRAINT promotion_pkey PRIMARY KEY (id);


--
-- Name: promotion_promotion_rule promotion_promotion_rule_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_promotion_rule
    ADD CONSTRAINT promotion_promotion_rule_pkey PRIMARY KEY (promotion_id, promotion_rule_id);


--
-- Name: promotion_rule promotion_rule_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_rule
    ADD CONSTRAINT promotion_rule_pkey PRIMARY KEY (id);


--
-- Name: promotion_rule_value promotion_rule_value_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_rule_value
    ADD CONSTRAINT promotion_rule_value_pkey PRIMARY KEY (id);


--
-- Name: provider_identity provider_identity_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.provider_identity
    ADD CONSTRAINT provider_identity_pkey PRIMARY KEY (id);


--
-- Name: publishable_api_key_sales_channel publishable_api_key_sales_channel_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.publishable_api_key_sales_channel
    ADD CONSTRAINT publishable_api_key_sales_channel_pkey PRIMARY KEY (publishable_key_id, sales_channel_id);


--
-- Name: refund refund_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.refund
    ADD CONSTRAINT refund_pkey PRIMARY KEY (id);


--
-- Name: refund_reason refund_reason_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.refund_reason
    ADD CONSTRAINT refund_reason_pkey PRIMARY KEY (id);


--
-- Name: region_country region_country_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.region_country
    ADD CONSTRAINT region_country_pkey PRIMARY KEY (iso_2);


--
-- Name: region_payment_provider region_payment_provider_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.region_payment_provider
    ADD CONSTRAINT region_payment_provider_pkey PRIMARY KEY (region_id, payment_provider_id);


--
-- Name: region region_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.region
    ADD CONSTRAINT region_pkey PRIMARY KEY (id);


--
-- Name: reservation_item reservation_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reservation_item
    ADD CONSTRAINT reservation_item_pkey PRIMARY KEY (id);


--
-- Name: return_fulfillment return_fulfillment_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return_fulfillment
    ADD CONSTRAINT return_fulfillment_pkey PRIMARY KEY (return_id, fulfillment_id);


--
-- Name: return_item return_item_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return_item
    ADD CONSTRAINT return_item_pkey PRIMARY KEY (id);


--
-- Name: return return_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return
    ADD CONSTRAINT return_pkey PRIMARY KEY (id);


--
-- Name: return_reason return_reason_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return_reason
    ADD CONSTRAINT return_reason_pkey PRIMARY KEY (id);


--
-- Name: sales_channel sales_channel_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sales_channel
    ADD CONSTRAINT sales_channel_pkey PRIMARY KEY (id);


--
-- Name: sales_channel_stock_location sales_channel_stock_location_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.sales_channel_stock_location
    ADD CONSTRAINT sales_channel_stock_location_pkey PRIMARY KEY (sales_channel_id, stock_location_id);


--
-- Name: script_migrations script_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.script_migrations
    ADD CONSTRAINT script_migrations_pkey PRIMARY KEY (id);


--
-- Name: service_zone service_zone_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_zone
    ADD CONSTRAINT service_zone_pkey PRIMARY KEY (id);


--
-- Name: shipping_option shipping_option_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_option
    ADD CONSTRAINT shipping_option_pkey PRIMARY KEY (id);


--
-- Name: shipping_option_price_set shipping_option_price_set_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_option_price_set
    ADD CONSTRAINT shipping_option_price_set_pkey PRIMARY KEY (shipping_option_id, price_set_id);


--
-- Name: shipping_option_rule shipping_option_rule_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_option_rule
    ADD CONSTRAINT shipping_option_rule_pkey PRIMARY KEY (id);


--
-- Name: shipping_option_type shipping_option_type_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_option_type
    ADD CONSTRAINT shipping_option_type_pkey PRIMARY KEY (id);


--
-- Name: shipping_profile shipping_profile_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_profile
    ADD CONSTRAINT shipping_profile_pkey PRIMARY KEY (id);


--
-- Name: stock_location_address stock_location_address_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_location_address
    ADD CONSTRAINT stock_location_address_pkey PRIMARY KEY (id);


--
-- Name: stock_location stock_location_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_location
    ADD CONSTRAINT stock_location_pkey PRIMARY KEY (id);


--
-- Name: store_currency store_currency_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.store_currency
    ADD CONSTRAINT store_currency_pkey PRIMARY KEY (id);


--
-- Name: store store_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.store
    ADD CONSTRAINT store_pkey PRIMARY KEY (id);


--
-- Name: tax_provider tax_provider_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tax_provider
    ADD CONSTRAINT tax_provider_pkey PRIMARY KEY (id);


--
-- Name: tax_rate tax_rate_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tax_rate
    ADD CONSTRAINT tax_rate_pkey PRIMARY KEY (id);


--
-- Name: tax_rate_rule tax_rate_rule_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tax_rate_rule
    ADD CONSTRAINT tax_rate_rule_pkey PRIMARY KEY (id);


--
-- Name: tax_region tax_region_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tax_region
    ADD CONSTRAINT tax_region_pkey PRIMARY KEY (id);


--
-- Name: user user_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."user"
    ADD CONSTRAINT user_pkey PRIMARY KEY (id);


--
-- Name: workflow_execution workflow_execution_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_execution
    ADD CONSTRAINT workflow_execution_pkey PRIMARY KEY (workflow_id, transaction_id, run_id);


--
-- Name: IDX_account_holder_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_account_holder_deleted_at" ON public.account_holder USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_account_holder_id_5cb3a0c0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_account_holder_id_5cb3a0c0" ON public.customer_account_holder USING btree (account_holder_id);


--
-- Name: IDX_account_holder_provider_id_external_id_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_account_holder_provider_id_external_id_unique" ON public.account_holder USING btree (provider_id, external_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_adjustment_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_adjustment_item_id" ON public.cart_line_item_adjustment USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_adjustment_shipping_method_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_adjustment_shipping_method_id" ON public.cart_shipping_method_adjustment USING btree (shipping_method_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_api_key_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_api_key_deleted_at" ON public.api_key USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_api_key_token_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_api_key_token_unique" ON public.api_key USING btree (token);


--
-- Name: IDX_api_key_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_api_key_type" ON public.api_key USING btree (type);


--
-- Name: IDX_application_method_allocation; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_application_method_allocation" ON public.promotion_application_method USING btree (allocation);


--
-- Name: IDX_application_method_target_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_application_method_target_type" ON public.promotion_application_method USING btree (target_type);


--
-- Name: IDX_application_method_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_application_method_type" ON public.promotion_application_method USING btree (type);


--
-- Name: IDX_auth_identity_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_auth_identity_deleted_at" ON public.auth_identity USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_campaign_budget_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_campaign_budget_type" ON public.promotion_campaign_budget USING btree (type);


--
-- Name: IDX_capture_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_capture_deleted_at" ON public.capture USING btree (deleted_at);


--
-- Name: IDX_capture_payment_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_capture_payment_id" ON public.capture USING btree (payment_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_cart_address_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_address_deleted_at" ON public.cart_address USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_cart_billing_address_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_billing_address_id" ON public.cart USING btree (billing_address_id) WHERE ((deleted_at IS NULL) AND (billing_address_id IS NOT NULL));


--
-- Name: IDX_cart_credit_line_reference_reference_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_credit_line_reference_reference_id" ON public.credit_line USING btree (reference, reference_id) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_cart_currency_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_currency_code" ON public.cart USING btree (currency_code);


--
-- Name: IDX_cart_customer_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_customer_id" ON public.cart USING btree (customer_id) WHERE ((deleted_at IS NULL) AND (customer_id IS NOT NULL));


--
-- Name: IDX_cart_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_deleted_at" ON public.cart USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_cart_id_-4a39f6c9; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_id_-4a39f6c9" ON public.cart_payment_collection USING btree (cart_id);


--
-- Name: IDX_cart_id_-71069c16; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_id_-71069c16" ON public.order_cart USING btree (cart_id);


--
-- Name: IDX_cart_id_-a9d4a70b; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_id_-a9d4a70b" ON public.cart_promotion USING btree (cart_id);


--
-- Name: IDX_cart_line_item_adjustment_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_line_item_adjustment_deleted_at" ON public.cart_line_item_adjustment USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_cart_line_item_adjustment_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_line_item_adjustment_item_id" ON public.cart_line_item_adjustment USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_cart_line_item_cart_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_line_item_cart_id" ON public.cart_line_item USING btree (cart_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_cart_line_item_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_line_item_deleted_at" ON public.cart_line_item USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_cart_line_item_tax_line_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_line_item_tax_line_deleted_at" ON public.cart_line_item_tax_line USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_cart_line_item_tax_line_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_line_item_tax_line_item_id" ON public.cart_line_item_tax_line USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_cart_region_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_region_id" ON public.cart USING btree (region_id) WHERE ((deleted_at IS NULL) AND (region_id IS NOT NULL));


--
-- Name: IDX_cart_sales_channel_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_sales_channel_id" ON public.cart USING btree (sales_channel_id) WHERE ((deleted_at IS NULL) AND (sales_channel_id IS NOT NULL));


--
-- Name: IDX_cart_shipping_address_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_shipping_address_id" ON public.cart USING btree (shipping_address_id) WHERE ((deleted_at IS NULL) AND (shipping_address_id IS NOT NULL));


--
-- Name: IDX_cart_shipping_method_adjustment_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_shipping_method_adjustment_deleted_at" ON public.cart_shipping_method_adjustment USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_cart_shipping_method_adjustment_shipping_method_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_shipping_method_adjustment_shipping_method_id" ON public.cart_shipping_method_adjustment USING btree (shipping_method_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_cart_shipping_method_cart_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_shipping_method_cart_id" ON public.cart_shipping_method USING btree (cart_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_cart_shipping_method_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_shipping_method_deleted_at" ON public.cart_shipping_method USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_cart_shipping_method_tax_line_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_shipping_method_tax_line_deleted_at" ON public.cart_shipping_method_tax_line USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_cart_shipping_method_tax_line_shipping_method_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_cart_shipping_method_tax_line_shipping_method_id" ON public.cart_shipping_method_tax_line USING btree (shipping_method_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_category_handle_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_category_handle_unique" ON public.product_category USING btree (handle) WHERE (deleted_at IS NULL);


--
-- Name: IDX_collection_handle_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_collection_handle_unique" ON public.product_collection USING btree (handle) WHERE (deleted_at IS NULL);


--
-- Name: IDX_credit_line_cart_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_credit_line_cart_id" ON public.credit_line USING btree (cart_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_credit_line_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_credit_line_deleted_at" ON public.credit_line USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_customer_address_customer_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_customer_address_customer_id" ON public.customer_address USING btree (customer_id);


--
-- Name: IDX_customer_address_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_customer_address_deleted_at" ON public.customer_address USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_customer_address_unique_customer_billing; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_customer_address_unique_customer_billing" ON public.customer_address USING btree (customer_id) WHERE (is_default_billing = true);


--
-- Name: IDX_customer_address_unique_customer_shipping; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_customer_address_unique_customer_shipping" ON public.customer_address USING btree (customer_id) WHERE (is_default_shipping = true);


--
-- Name: IDX_customer_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_customer_deleted_at" ON public.customer USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_customer_email_has_account_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_customer_email_has_account_unique" ON public.customer USING btree (email, has_account) WHERE (deleted_at IS NULL);


--
-- Name: IDX_customer_group_customer_customer_group_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_customer_group_customer_customer_group_id" ON public.customer_group_customer USING btree (customer_group_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_customer_group_customer_customer_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_customer_group_customer_customer_id" ON public.customer_group_customer USING btree (customer_id);


--
-- Name: IDX_customer_group_customer_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_customer_group_customer_deleted_at" ON public.customer_group_customer USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_customer_group_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_customer_group_deleted_at" ON public.customer_group USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_customer_group_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_customer_group_name" ON public.customer_group USING btree (name) WHERE (deleted_at IS NULL);


--
-- Name: IDX_customer_group_name_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_customer_group_name_unique" ON public.customer_group USING btree (name) WHERE (deleted_at IS NULL);


--
-- Name: IDX_customer_id_5cb3a0c0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_customer_id_5cb3a0c0" ON public.customer_account_holder USING btree (customer_id);


--
-- Name: IDX_deleted_at_-1d67bae40; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-1d67bae40" ON public.publishable_api_key_sales_channel USING btree (deleted_at);


--
-- Name: IDX_deleted_at_-1e5992737; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-1e5992737" ON public.location_fulfillment_provider USING btree (deleted_at);


--
-- Name: IDX_deleted_at_-31ea43a; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-31ea43a" ON public.return_fulfillment USING btree (deleted_at);


--
-- Name: IDX_deleted_at_-4a39f6c9; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-4a39f6c9" ON public.cart_payment_collection USING btree (deleted_at);


--
-- Name: IDX_deleted_at_-71069c16; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-71069c16" ON public.order_cart USING btree (deleted_at);


--
-- Name: IDX_deleted_at_-71518339; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-71518339" ON public.order_promotion USING btree (deleted_at);


--
-- Name: IDX_deleted_at_-a9d4a70b; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-a9d4a70b" ON public.cart_promotion USING btree (deleted_at);


--
-- Name: IDX_deleted_at_-e88adb96; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-e88adb96" ON public.location_fulfillment_set USING btree (deleted_at);


--
-- Name: IDX_deleted_at_-e8d2543e; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_-e8d2543e" ON public.order_fulfillment USING btree (deleted_at);


--
-- Name: IDX_deleted_at_17a262437; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_17a262437" ON public.product_shipping_profile USING btree (deleted_at);


--
-- Name: IDX_deleted_at_17b4c4e35; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_17b4c4e35" ON public.product_variant_inventory_item USING btree (deleted_at);


--
-- Name: IDX_deleted_at_1c934dab0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_1c934dab0" ON public.region_payment_provider USING btree (deleted_at);


--
-- Name: IDX_deleted_at_20b454295; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_20b454295" ON public.product_sales_channel USING btree (deleted_at);


--
-- Name: IDX_deleted_at_26d06f470; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_26d06f470" ON public.sales_channel_stock_location USING btree (deleted_at);


--
-- Name: IDX_deleted_at_52b23597; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_52b23597" ON public.product_variant_price_set USING btree (deleted_at);


--
-- Name: IDX_deleted_at_5cb3a0c0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_5cb3a0c0" ON public.customer_account_holder USING btree (deleted_at);


--
-- Name: IDX_deleted_at_ba32fa9c; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_ba32fa9c" ON public.shipping_option_price_set USING btree (deleted_at);


--
-- Name: IDX_deleted_at_f42b9949; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_deleted_at_f42b9949" ON public.order_payment_collection USING btree (deleted_at);


--
-- Name: IDX_fulfillment_address_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_address_deleted_at" ON public.fulfillment_address USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_fulfillment_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_deleted_at" ON public.fulfillment USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_fulfillment_id_-31ea43a; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_id_-31ea43a" ON public.return_fulfillment USING btree (fulfillment_id);


--
-- Name: IDX_fulfillment_id_-e8d2543e; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_id_-e8d2543e" ON public.order_fulfillment USING btree (fulfillment_id);


--
-- Name: IDX_fulfillment_item_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_item_deleted_at" ON public.fulfillment_item USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_fulfillment_item_fulfillment_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_item_fulfillment_id" ON public.fulfillment_item USING btree (fulfillment_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_fulfillment_item_inventory_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_item_inventory_item_id" ON public.fulfillment_item USING btree (inventory_item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_fulfillment_item_line_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_item_line_item_id" ON public.fulfillment_item USING btree (line_item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_fulfillment_label_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_label_deleted_at" ON public.fulfillment_label USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_fulfillment_label_fulfillment_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_label_fulfillment_id" ON public.fulfillment_label USING btree (fulfillment_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_fulfillment_location_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_location_id" ON public.fulfillment USING btree (location_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_fulfillment_provider_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_provider_deleted_at" ON public.fulfillment_provider USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_fulfillment_provider_id_-1e5992737; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_provider_id_-1e5992737" ON public.location_fulfillment_provider USING btree (fulfillment_provider_id);


--
-- Name: IDX_fulfillment_set_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_set_deleted_at" ON public.fulfillment_set USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_fulfillment_set_id_-e88adb96; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_set_id_-e88adb96" ON public.location_fulfillment_set USING btree (fulfillment_set_id);


--
-- Name: IDX_fulfillment_set_name_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_fulfillment_set_name_unique" ON public.fulfillment_set USING btree (name) WHERE (deleted_at IS NULL);


--
-- Name: IDX_fulfillment_shipping_option_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_fulfillment_shipping_option_id" ON public.fulfillment USING btree (shipping_option_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_geo_zone_city; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_geo_zone_city" ON public.geo_zone USING btree (city) WHERE ((deleted_at IS NULL) AND (city IS NOT NULL));


--
-- Name: IDX_geo_zone_country_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_geo_zone_country_code" ON public.geo_zone USING btree (country_code) WHERE (deleted_at IS NULL);


--
-- Name: IDX_geo_zone_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_geo_zone_deleted_at" ON public.geo_zone USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_geo_zone_province_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_geo_zone_province_code" ON public.geo_zone USING btree (province_code) WHERE ((deleted_at IS NULL) AND (province_code IS NOT NULL));


--
-- Name: IDX_geo_zone_service_zone_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_geo_zone_service_zone_id" ON public.geo_zone USING btree (service_zone_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_id_-1d67bae40; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-1d67bae40" ON public.publishable_api_key_sales_channel USING btree (id);


--
-- Name: IDX_id_-1e5992737; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-1e5992737" ON public.location_fulfillment_provider USING btree (id);


--
-- Name: IDX_id_-31ea43a; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-31ea43a" ON public.return_fulfillment USING btree (id);


--
-- Name: IDX_id_-4a39f6c9; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-4a39f6c9" ON public.cart_payment_collection USING btree (id);


--
-- Name: IDX_id_-71069c16; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-71069c16" ON public.order_cart USING btree (id);


--
-- Name: IDX_id_-71518339; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-71518339" ON public.order_promotion USING btree (id);


--
-- Name: IDX_id_-a9d4a70b; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-a9d4a70b" ON public.cart_promotion USING btree (id);


--
-- Name: IDX_id_-e88adb96; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-e88adb96" ON public.location_fulfillment_set USING btree (id);


--
-- Name: IDX_id_-e8d2543e; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_-e8d2543e" ON public.order_fulfillment USING btree (id);


--
-- Name: IDX_id_17a262437; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_17a262437" ON public.product_shipping_profile USING btree (id);


--
-- Name: IDX_id_17b4c4e35; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_17b4c4e35" ON public.product_variant_inventory_item USING btree (id);


--
-- Name: IDX_id_1c934dab0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_1c934dab0" ON public.region_payment_provider USING btree (id);


--
-- Name: IDX_id_20b454295; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_20b454295" ON public.product_sales_channel USING btree (id);


--
-- Name: IDX_id_26d06f470; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_26d06f470" ON public.sales_channel_stock_location USING btree (id);


--
-- Name: IDX_id_52b23597; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_52b23597" ON public.product_variant_price_set USING btree (id);


--
-- Name: IDX_id_5cb3a0c0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_5cb3a0c0" ON public.customer_account_holder USING btree (id);


--
-- Name: IDX_id_ba32fa9c; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_ba32fa9c" ON public.shipping_option_price_set USING btree (id);


--
-- Name: IDX_id_f42b9949; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_id_f42b9949" ON public.order_payment_collection USING btree (id);


--
-- Name: IDX_image_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_image_deleted_at" ON public.image USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_image_product_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_image_product_id" ON public.image USING btree (product_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_inventory_item_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_inventory_item_deleted_at" ON public.inventory_item USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_inventory_item_id_17b4c4e35; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_inventory_item_id_17b4c4e35" ON public.product_variant_inventory_item USING btree (inventory_item_id);


--
-- Name: IDX_inventory_item_sku; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_inventory_item_sku" ON public.inventory_item USING btree (sku) WHERE (deleted_at IS NULL);


--
-- Name: IDX_inventory_level_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_inventory_level_deleted_at" ON public.inventory_level USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_inventory_level_inventory_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_inventory_level_inventory_item_id" ON public.inventory_level USING btree (inventory_item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_inventory_level_item_location; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_inventory_level_item_location" ON public.inventory_level USING btree (inventory_item_id, location_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_inventory_level_location_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_inventory_level_location_id" ON public.inventory_level USING btree (location_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_inventory_level_location_id_inventory_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_inventory_level_location_id_inventory_item_id" ON public.inventory_level USING btree (inventory_item_id, location_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_invite_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_invite_deleted_at" ON public.invite USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_invite_email_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_invite_email_unique" ON public.invite USING btree (email) WHERE (deleted_at IS NULL);


--
-- Name: IDX_invite_token; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_invite_token" ON public.invite USING btree (token) WHERE (deleted_at IS NULL);


--
-- Name: IDX_line_item_adjustment_promotion_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_line_item_adjustment_promotion_id" ON public.cart_line_item_adjustment USING btree (promotion_id) WHERE ((deleted_at IS NULL) AND (promotion_id IS NOT NULL));


--
-- Name: IDX_line_item_cart_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_line_item_cart_id" ON public.cart_line_item USING btree (cart_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_line_item_product_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_line_item_product_id" ON public.cart_line_item USING btree (product_id) WHERE ((deleted_at IS NULL) AND (product_id IS NOT NULL));


--
-- Name: IDX_line_item_product_type_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_line_item_product_type_id" ON public.cart_line_item USING btree (product_type_id) WHERE ((deleted_at IS NULL) AND (product_type_id IS NOT NULL));


--
-- Name: IDX_line_item_tax_line_tax_rate_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_line_item_tax_line_tax_rate_id" ON public.cart_line_item_tax_line USING btree (tax_rate_id) WHERE ((deleted_at IS NULL) AND (tax_rate_id IS NOT NULL));


--
-- Name: IDX_line_item_variant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_line_item_variant_id" ON public.cart_line_item USING btree (variant_id) WHERE ((deleted_at IS NULL) AND (variant_id IS NOT NULL));


--
-- Name: IDX_notification_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_notification_deleted_at" ON public.notification USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_notification_idempotency_key_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_notification_idempotency_key_unique" ON public.notification USING btree (idempotency_key) WHERE (deleted_at IS NULL);


--
-- Name: IDX_notification_provider_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_notification_provider_deleted_at" ON public.notification_provider USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_notification_provider_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_notification_provider_id" ON public.notification USING btree (provider_id);


--
-- Name: IDX_notification_receiver_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_notification_receiver_id" ON public.notification USING btree (receiver_id);


--
-- Name: IDX_option_product_id_title_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_option_product_id_title_unique" ON public.product_option USING btree (product_id, title) WHERE (deleted_at IS NULL);


--
-- Name: IDX_option_value_option_id_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_option_value_option_id_unique" ON public.product_option_value USING btree (option_id, value) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_address_customer_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_address_customer_id" ON public.order_address USING btree (customer_id);


--
-- Name: IDX_order_address_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_address_deleted_at" ON public.order_address USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_billing_address_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_billing_address_id" ON public."order" USING btree (billing_address_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_change_action_claim_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_action_claim_id" ON public.order_change_action USING btree (claim_id) WHERE ((claim_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_change_action_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_action_deleted_at" ON public.order_change_action USING btree (deleted_at);


--
-- Name: IDX_order_change_action_exchange_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_action_exchange_id" ON public.order_change_action USING btree (exchange_id) WHERE ((exchange_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_change_action_order_change_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_action_order_change_id" ON public.order_change_action USING btree (order_change_id);


--
-- Name: IDX_order_change_action_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_action_order_id" ON public.order_change_action USING btree (order_id);


--
-- Name: IDX_order_change_action_ordering; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_action_ordering" ON public.order_change_action USING btree (ordering);


--
-- Name: IDX_order_change_action_return_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_action_return_id" ON public.order_change_action USING btree (return_id) WHERE ((return_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_change_change_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_change_type" ON public.order_change USING btree (change_type);


--
-- Name: IDX_order_change_claim_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_claim_id" ON public.order_change USING btree (claim_id) WHERE ((claim_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_change_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_deleted_at" ON public.order_change USING btree (deleted_at);


--
-- Name: IDX_order_change_exchange_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_exchange_id" ON public.order_change USING btree (exchange_id) WHERE ((exchange_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_change_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_order_id" ON public.order_change USING btree (order_id);


--
-- Name: IDX_order_change_order_id_version; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_order_id_version" ON public.order_change USING btree (order_id, version);


--
-- Name: IDX_order_change_return_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_return_id" ON public.order_change USING btree (return_id) WHERE ((return_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_change_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_change_status" ON public.order_change USING btree (status);


--
-- Name: IDX_order_claim_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_claim_deleted_at" ON public.order_claim USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_claim_display_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_claim_display_id" ON public.order_claim USING btree (display_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_claim_item_claim_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_claim_item_claim_id" ON public.order_claim_item USING btree (claim_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_claim_item_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_claim_item_deleted_at" ON public.order_claim_item USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_claim_item_image_claim_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_claim_item_image_claim_item_id" ON public.order_claim_item_image USING btree (claim_item_id) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_order_claim_item_image_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_claim_item_image_deleted_at" ON public.order_claim_item_image USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_order_claim_item_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_claim_item_item_id" ON public.order_claim_item USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_claim_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_claim_order_id" ON public.order_claim USING btree (order_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_claim_return_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_claim_return_id" ON public.order_claim USING btree (return_id) WHERE ((return_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_credit_line_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_credit_line_deleted_at" ON public.order_credit_line USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_order_credit_line_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_credit_line_order_id" ON public.order_credit_line USING btree (order_id) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_order_currency_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_currency_code" ON public."order" USING btree (currency_code) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_customer_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_customer_id" ON public."order" USING btree (customer_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_deleted_at" ON public."order" USING btree (deleted_at);


--
-- Name: IDX_order_display_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_display_id" ON public."order" USING btree (display_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_exchange_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_exchange_deleted_at" ON public.order_exchange USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_exchange_display_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_exchange_display_id" ON public.order_exchange USING btree (display_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_exchange_item_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_exchange_item_deleted_at" ON public.order_exchange_item USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_exchange_item_exchange_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_exchange_item_exchange_id" ON public.order_exchange_item USING btree (exchange_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_exchange_item_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_exchange_item_item_id" ON public.order_exchange_item USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_exchange_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_exchange_order_id" ON public.order_exchange USING btree (order_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_exchange_return_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_exchange_return_id" ON public.order_exchange USING btree (return_id) WHERE ((return_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_id_-71069c16; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_id_-71069c16" ON public.order_cart USING btree (order_id);


--
-- Name: IDX_order_id_-71518339; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_id_-71518339" ON public.order_promotion USING btree (order_id);


--
-- Name: IDX_order_id_-e8d2543e; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_id_-e8d2543e" ON public.order_fulfillment USING btree (order_id);


--
-- Name: IDX_order_id_f42b9949; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_id_f42b9949" ON public.order_payment_collection USING btree (order_id);


--
-- Name: IDX_order_is_draft_order; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_is_draft_order" ON public."order" USING btree (is_draft_order) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_item_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_item_deleted_at" ON public.order_item USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_order_item_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_item_item_id" ON public.order_item USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_item_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_item_order_id" ON public.order_item USING btree (order_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_item_order_id_version; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_item_order_id_version" ON public.order_item USING btree (order_id, version) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_line_item_adjustment_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_line_item_adjustment_item_id" ON public.order_line_item_adjustment USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_line_item_product_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_line_item_product_id" ON public.order_line_item USING btree (product_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_line_item_tax_line_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_line_item_tax_line_item_id" ON public.order_line_item_tax_line USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_line_item_variant_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_line_item_variant_id" ON public.order_line_item USING btree (variant_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_region_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_region_id" ON public."order" USING btree (region_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_shipping_address_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_address_id" ON public."order" USING btree (shipping_address_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_shipping_claim_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_claim_id" ON public.order_shipping USING btree (claim_id) WHERE ((claim_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_shipping_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_deleted_at" ON public.order_shipping USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_order_shipping_exchange_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_exchange_id" ON public.order_shipping USING btree (exchange_id) WHERE ((exchange_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_shipping_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_item_id" ON public.order_shipping USING btree (shipping_method_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_shipping_method_adjustment_shipping_method_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_method_adjustment_shipping_method_id" ON public.order_shipping_method_adjustment USING btree (shipping_method_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_shipping_method_shipping_option_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_method_shipping_option_id" ON public.order_shipping_method USING btree (shipping_option_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_shipping_method_tax_line_shipping_method_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_method_tax_line_shipping_method_id" ON public.order_shipping_method_tax_line USING btree (shipping_method_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_shipping_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_order_id" ON public.order_shipping USING btree (order_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_shipping_order_id_version; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_order_id_version" ON public.order_shipping USING btree (order_id, version) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_shipping_return_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_shipping_return_id" ON public.order_shipping USING btree (return_id) WHERE ((return_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_summary_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_summary_deleted_at" ON public.order_summary USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_order_summary_order_id_version; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_summary_order_id_version" ON public.order_summary USING btree (order_id, version) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_transaction_claim_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_transaction_claim_id" ON public.order_transaction USING btree (claim_id) WHERE ((claim_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_transaction_currency_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_transaction_currency_code" ON public.order_transaction USING btree (currency_code) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_transaction_exchange_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_transaction_exchange_id" ON public.order_transaction USING btree (exchange_id) WHERE ((exchange_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_order_transaction_order_id_version; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_transaction_order_id_version" ON public.order_transaction USING btree (order_id, version) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_transaction_reference_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_transaction_reference_id" ON public.order_transaction USING btree (reference_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_order_transaction_return_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_order_transaction_return_id" ON public.order_transaction USING btree (return_id) WHERE ((return_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_payment_collection_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_collection_deleted_at" ON public.payment_collection USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_payment_collection_id_-4a39f6c9; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_collection_id_-4a39f6c9" ON public.cart_payment_collection USING btree (payment_collection_id);


--
-- Name: IDX_payment_collection_id_f42b9949; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_collection_id_f42b9949" ON public.order_payment_collection USING btree (payment_collection_id);


--
-- Name: IDX_payment_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_deleted_at" ON public.payment USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_payment_payment_collection_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_payment_collection_id" ON public.payment USING btree (payment_collection_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_payment_payment_session_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_payment_session_id" ON public.payment USING btree (payment_session_id);


--
-- Name: IDX_payment_payment_session_id_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_payment_payment_session_id_unique" ON public.payment USING btree (payment_session_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_payment_provider_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_provider_deleted_at" ON public.payment_provider USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_payment_provider_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_provider_id" ON public.payment USING btree (provider_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_payment_provider_id_1c934dab0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_provider_id_1c934dab0" ON public.region_payment_provider USING btree (payment_provider_id);


--
-- Name: IDX_payment_session_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_session_deleted_at" ON public.payment_session USING btree (deleted_at);


--
-- Name: IDX_payment_session_payment_collection_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_payment_session_payment_collection_id" ON public.payment_session USING btree (payment_collection_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_currency_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_currency_code" ON public.price USING btree (currency_code) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_deleted_at" ON public.price USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_price_list_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_list_deleted_at" ON public.price_list USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_price_list_rule_attribute; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_list_rule_attribute" ON public.price_list_rule USING btree (attribute) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_list_rule_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_list_rule_deleted_at" ON public.price_list_rule USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_price_list_rule_price_list_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_list_rule_price_list_id" ON public.price_list_rule USING btree (price_list_id) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_price_preference_attribute_value; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_price_preference_attribute_value" ON public.price_preference USING btree (attribute, value) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_preference_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_preference_deleted_at" ON public.price_preference USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_price_price_list_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_price_list_id" ON public.price USING btree (price_list_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_price_set_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_price_set_id" ON public.price USING btree (price_set_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_rule_attribute; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_rule_attribute" ON public.price_rule USING btree (attribute) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_rule_attribute_value; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_rule_attribute_value" ON public.price_rule USING btree (attribute, value) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_rule_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_rule_deleted_at" ON public.price_rule USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_price_rule_operator; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_rule_operator" ON public.price_rule USING btree (operator);


--
-- Name: IDX_price_rule_operator_value; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_rule_operator_value" ON public.price_rule USING btree (operator, value) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_rule_price_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_rule_price_id" ON public.price_rule USING btree (price_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_rule_price_id_attribute_operator_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_price_rule_price_id_attribute_operator_unique" ON public.price_rule USING btree (price_id, attribute, operator) WHERE (deleted_at IS NULL);


--
-- Name: IDX_price_set_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_set_deleted_at" ON public.price_set USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_price_set_id_52b23597; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_set_id_52b23597" ON public.product_variant_price_set USING btree (price_set_id);


--
-- Name: IDX_price_set_id_ba32fa9c; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_price_set_id_ba32fa9c" ON public.shipping_option_price_set USING btree (price_set_id);


--
-- Name: IDX_product_category_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_category_deleted_at" ON public.product_collection USING btree (deleted_at);


--
-- Name: IDX_product_category_parent_category_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_category_parent_category_id" ON public.product_category USING btree (parent_category_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_category_path; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_category_path" ON public.product_category USING btree (mpath) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_collection_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_collection_deleted_at" ON public.product_collection USING btree (deleted_at);


--
-- Name: IDX_product_collection_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_collection_id" ON public.product USING btree (collection_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_deleted_at" ON public.product USING btree (deleted_at);


--
-- Name: IDX_product_handle_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_product_handle_unique" ON public.product USING btree (handle) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_id_17a262437; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_id_17a262437" ON public.product_shipping_profile USING btree (product_id);


--
-- Name: IDX_product_id_20b454295; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_id_20b454295" ON public.product_sales_channel USING btree (product_id);


--
-- Name: IDX_product_image_url; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_image_url" ON public.image USING btree (url) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_option_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_option_deleted_at" ON public.product_option USING btree (deleted_at);


--
-- Name: IDX_product_option_product_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_option_product_id" ON public.product_option USING btree (product_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_option_value_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_option_value_deleted_at" ON public.product_option_value USING btree (deleted_at);


--
-- Name: IDX_product_option_value_option_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_option_value_option_id" ON public.product_option_value USING btree (option_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_tag_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_tag_deleted_at" ON public.product_tag USING btree (deleted_at);


--
-- Name: IDX_product_type_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_type_deleted_at" ON public.product_type USING btree (deleted_at);


--
-- Name: IDX_product_type_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_type_id" ON public.product USING btree (type_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_variant_barcode_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_product_variant_barcode_unique" ON public.product_variant USING btree (barcode) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_variant_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_variant_deleted_at" ON public.product_variant USING btree (deleted_at);


--
-- Name: IDX_product_variant_ean_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_product_variant_ean_unique" ON public.product_variant USING btree (ean) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_variant_id_product_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_variant_id_product_id" ON public.product_variant USING btree (id, product_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_variant_product_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_product_variant_product_id" ON public.product_variant USING btree (product_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_variant_sku_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_product_variant_sku_unique" ON public.product_variant USING btree (sku) WHERE (deleted_at IS NULL);


--
-- Name: IDX_product_variant_upc_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_product_variant_upc_unique" ON public.product_variant USING btree (upc) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_application_method_currency_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_application_method_currency_code" ON public.promotion_application_method USING btree (currency_code) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_promotion_application_method_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_application_method_deleted_at" ON public.promotion_application_method USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_application_method_promotion_id_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_promotion_application_method_promotion_id_unique" ON public.promotion_application_method USING btree (promotion_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_campaign_budget_campaign_id_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_promotion_campaign_budget_campaign_id_unique" ON public.promotion_campaign_budget USING btree (campaign_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_campaign_budget_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_campaign_budget_deleted_at" ON public.promotion_campaign_budget USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_campaign_campaign_identifier_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_promotion_campaign_campaign_identifier_unique" ON public.promotion_campaign USING btree (campaign_identifier) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_campaign_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_campaign_deleted_at" ON public.promotion_campaign USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_campaign_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_campaign_id" ON public.promotion USING btree (campaign_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_deleted_at" ON public.promotion USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_id_-71518339; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_id_-71518339" ON public.order_promotion USING btree (promotion_id);


--
-- Name: IDX_promotion_id_-a9d4a70b; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_id_-a9d4a70b" ON public.cart_promotion USING btree (promotion_id);


--
-- Name: IDX_promotion_rule_attribute; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_rule_attribute" ON public.promotion_rule USING btree (attribute);


--
-- Name: IDX_promotion_rule_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_rule_deleted_at" ON public.promotion_rule USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_rule_operator; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_rule_operator" ON public.promotion_rule USING btree (operator);


--
-- Name: IDX_promotion_rule_value_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_rule_value_deleted_at" ON public.promotion_rule_value USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_rule_value_promotion_rule_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_rule_value_promotion_rule_id" ON public.promotion_rule_value USING btree (promotion_rule_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_status" ON public.promotion USING btree (status) WHERE (deleted_at IS NULL);


--
-- Name: IDX_promotion_type; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_promotion_type" ON public.promotion USING btree (type);


--
-- Name: IDX_provider_identity_auth_identity_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_provider_identity_auth_identity_id" ON public.provider_identity USING btree (auth_identity_id);


--
-- Name: IDX_provider_identity_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_provider_identity_deleted_at" ON public.provider_identity USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_provider_identity_provider_entity_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_provider_identity_provider_entity_id" ON public.provider_identity USING btree (entity_id, provider);


--
-- Name: IDX_publishable_key_id_-1d67bae40; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_publishable_key_id_-1d67bae40" ON public.publishable_api_key_sales_channel USING btree (publishable_key_id);


--
-- Name: IDX_refund_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_refund_deleted_at" ON public.refund USING btree (deleted_at);


--
-- Name: IDX_refund_payment_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_refund_payment_id" ON public.refund USING btree (payment_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_refund_reason_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_refund_reason_deleted_at" ON public.refund_reason USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_refund_refund_reason_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_refund_refund_reason_id" ON public.refund USING btree (refund_reason_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_region_country_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_region_country_deleted_at" ON public.region_country USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_region_country_region_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_region_country_region_id" ON public.region_country USING btree (region_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_region_country_region_id_iso_2_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_region_country_region_id_iso_2_unique" ON public.region_country USING btree (region_id, iso_2);


--
-- Name: IDX_region_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_region_deleted_at" ON public.region USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_region_id_1c934dab0; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_region_id_1c934dab0" ON public.region_payment_provider USING btree (region_id);


--
-- Name: IDX_reservation_item_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_reservation_item_deleted_at" ON public.reservation_item USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_reservation_item_inventory_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_reservation_item_inventory_item_id" ON public.reservation_item USING btree (inventory_item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_reservation_item_line_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_reservation_item_line_item_id" ON public.reservation_item USING btree (line_item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_reservation_item_location_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_reservation_item_location_id" ON public.reservation_item USING btree (location_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_return_claim_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_return_claim_id" ON public.return USING btree (claim_id) WHERE ((claim_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_return_display_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_return_display_id" ON public.return USING btree (display_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_return_exchange_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_return_exchange_id" ON public.return USING btree (exchange_id) WHERE ((exchange_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_return_id_-31ea43a; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_return_id_-31ea43a" ON public.return_fulfillment USING btree (return_id);


--
-- Name: IDX_return_item_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_return_item_deleted_at" ON public.return_item USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_return_item_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_return_item_item_id" ON public.return_item USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_return_item_reason_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_return_item_reason_id" ON public.return_item USING btree (reason_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_return_item_return_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_return_item_return_id" ON public.return_item USING btree (return_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_return_order_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_return_order_id" ON public.return USING btree (order_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_return_reason_value; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_return_reason_value" ON public.return_reason USING btree (value) WHERE (deleted_at IS NULL);


--
-- Name: IDX_sales_channel_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_sales_channel_deleted_at" ON public.sales_channel USING btree (deleted_at);


--
-- Name: IDX_sales_channel_id_-1d67bae40; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_sales_channel_id_-1d67bae40" ON public.publishable_api_key_sales_channel USING btree (sales_channel_id);


--
-- Name: IDX_sales_channel_id_20b454295; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_sales_channel_id_20b454295" ON public.product_sales_channel USING btree (sales_channel_id);


--
-- Name: IDX_sales_channel_id_26d06f470; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_sales_channel_id_26d06f470" ON public.sales_channel_stock_location USING btree (sales_channel_id);


--
-- Name: IDX_service_zone_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_service_zone_deleted_at" ON public.service_zone USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_service_zone_fulfillment_set_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_service_zone_fulfillment_set_id" ON public.service_zone USING btree (fulfillment_set_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_service_zone_name_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_service_zone_name_unique" ON public.service_zone USING btree (name) WHERE (deleted_at IS NULL);


--
-- Name: IDX_shipping_method_adjustment_promotion_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_method_adjustment_promotion_id" ON public.cart_shipping_method_adjustment USING btree (promotion_id) WHERE ((deleted_at IS NULL) AND (promotion_id IS NOT NULL));


--
-- Name: IDX_shipping_method_cart_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_method_cart_id" ON public.cart_shipping_method USING btree (cart_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_shipping_method_option_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_method_option_id" ON public.cart_shipping_method USING btree (shipping_option_id) WHERE ((deleted_at IS NULL) AND (shipping_option_id IS NOT NULL));


--
-- Name: IDX_shipping_method_tax_line_tax_rate_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_method_tax_line_tax_rate_id" ON public.cart_shipping_method_tax_line USING btree (tax_rate_id) WHERE ((deleted_at IS NULL) AND (tax_rate_id IS NOT NULL));


--
-- Name: IDX_shipping_option_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_option_deleted_at" ON public.shipping_option USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_shipping_option_id_ba32fa9c; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_option_id_ba32fa9c" ON public.shipping_option_price_set USING btree (shipping_option_id);


--
-- Name: IDX_shipping_option_provider_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_option_provider_id" ON public.shipping_option USING btree (provider_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_shipping_option_rule_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_option_rule_deleted_at" ON public.shipping_option_rule USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_shipping_option_rule_shipping_option_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_option_rule_shipping_option_id" ON public.shipping_option_rule USING btree (shipping_option_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_shipping_option_service_zone_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_option_service_zone_id" ON public.shipping_option USING btree (service_zone_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_shipping_option_shipping_profile_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_option_shipping_profile_id" ON public.shipping_option USING btree (shipping_profile_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_shipping_option_type_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_option_type_deleted_at" ON public.shipping_option_type USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_shipping_profile_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_profile_deleted_at" ON public.shipping_profile USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_shipping_profile_id_17a262437; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_shipping_profile_id_17a262437" ON public.product_shipping_profile USING btree (shipping_profile_id);


--
-- Name: IDX_shipping_profile_name_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_shipping_profile_name_unique" ON public.shipping_profile USING btree (name) WHERE (deleted_at IS NULL);


--
-- Name: IDX_single_default_region; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_single_default_region" ON public.tax_rate USING btree (tax_region_id) WHERE ((is_default = true) AND (deleted_at IS NULL));


--
-- Name: IDX_stock_location_address_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_stock_location_address_deleted_at" ON public.stock_location_address USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_stock_location_address_id_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_stock_location_address_id_unique" ON public.stock_location USING btree (address_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_stock_location_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_stock_location_deleted_at" ON public.stock_location USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_stock_location_id_-1e5992737; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_stock_location_id_-1e5992737" ON public.location_fulfillment_provider USING btree (stock_location_id);


--
-- Name: IDX_stock_location_id_-e88adb96; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_stock_location_id_-e88adb96" ON public.location_fulfillment_set USING btree (stock_location_id);


--
-- Name: IDX_stock_location_id_26d06f470; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_stock_location_id_26d06f470" ON public.sales_channel_stock_location USING btree (stock_location_id);


--
-- Name: IDX_store_currency_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_store_currency_deleted_at" ON public.store_currency USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_store_currency_store_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_store_currency_store_id" ON public.store_currency USING btree (store_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_store_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_store_deleted_at" ON public.store USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_tag_value_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_tag_value_unique" ON public.product_tag USING btree (value) WHERE (deleted_at IS NULL);


--
-- Name: IDX_tax_line_item_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_line_item_id" ON public.cart_line_item_tax_line USING btree (item_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_tax_line_shipping_method_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_line_shipping_method_id" ON public.cart_shipping_method_tax_line USING btree (shipping_method_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_tax_provider_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_provider_deleted_at" ON public.tax_provider USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_tax_rate_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_rate_deleted_at" ON public.tax_rate USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_tax_rate_rule_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_rate_rule_deleted_at" ON public.tax_rate_rule USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_tax_rate_rule_reference_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_rate_rule_reference_id" ON public.tax_rate_rule USING btree (reference_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_tax_rate_rule_tax_rate_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_rate_rule_tax_rate_id" ON public.tax_rate_rule USING btree (tax_rate_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_tax_rate_rule_unique_rate_reference; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_tax_rate_rule_unique_rate_reference" ON public.tax_rate_rule USING btree (tax_rate_id, reference_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_tax_rate_tax_region_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_rate_tax_region_id" ON public.tax_rate USING btree (tax_region_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_tax_region_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_region_deleted_at" ON public.tax_region USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_tax_region_parent_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_region_parent_id" ON public.tax_region USING btree (parent_id);


--
-- Name: IDX_tax_region_provider_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_tax_region_provider_id" ON public.tax_region USING btree (provider_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_tax_region_unique_country_nullable_province; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_tax_region_unique_country_nullable_province" ON public.tax_region USING btree (country_code) WHERE ((province_code IS NULL) AND (deleted_at IS NULL));


--
-- Name: IDX_tax_region_unique_country_province; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_tax_region_unique_country_province" ON public.tax_region USING btree (country_code, province_code) WHERE (deleted_at IS NULL);


--
-- Name: IDX_type_value_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_type_value_unique" ON public.product_type USING btree (value) WHERE (deleted_at IS NULL);


--
-- Name: IDX_unique_promotion_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_unique_promotion_code" ON public.promotion USING btree (code) WHERE (deleted_at IS NULL);


--
-- Name: IDX_user_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_user_deleted_at" ON public."user" USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: IDX_user_email_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_user_email_unique" ON public."user" USING btree (email) WHERE (deleted_at IS NULL);


--
-- Name: IDX_variant_id_17b4c4e35; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_variant_id_17b4c4e35" ON public.product_variant_inventory_item USING btree (variant_id);


--
-- Name: IDX_variant_id_52b23597; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_variant_id_52b23597" ON public.product_variant_price_set USING btree (variant_id);


--
-- Name: IDX_workflow_execution_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_workflow_execution_deleted_at" ON public.workflow_execution USING btree (deleted_at) WHERE (deleted_at IS NULL);


--
-- Name: IDX_workflow_execution_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_workflow_execution_id" ON public.workflow_execution USING btree (id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_workflow_execution_state; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_workflow_execution_state" ON public.workflow_execution USING btree (state) WHERE (deleted_at IS NULL);


--
-- Name: IDX_workflow_execution_transaction_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_workflow_execution_transaction_id" ON public.workflow_execution USING btree (transaction_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_workflow_execution_workflow_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "IDX_workflow_execution_workflow_id" ON public.workflow_execution USING btree (workflow_id) WHERE (deleted_at IS NULL);


--
-- Name: IDX_workflow_execution_workflow_id_transaction_id_run_id_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "IDX_workflow_execution_workflow_id_transaction_id_run_id_unique" ON public.workflow_execution USING btree (workflow_id, transaction_id, run_id) WHERE (deleted_at IS NULL);


--
-- Name: idx_script_name_unique; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_script_name_unique ON public.script_migrations USING btree (script_name);


--
-- Name: tax_rate_rule FK_tax_rate_rule_tax_rate_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tax_rate_rule
    ADD CONSTRAINT "FK_tax_rate_rule_tax_rate_id" FOREIGN KEY (tax_rate_id) REFERENCES public.tax_rate(id) ON DELETE CASCADE;


--
-- Name: tax_rate FK_tax_rate_tax_region_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tax_rate
    ADD CONSTRAINT "FK_tax_rate_tax_region_id" FOREIGN KEY (tax_region_id) REFERENCES public.tax_region(id) ON DELETE CASCADE;


--
-- Name: tax_region FK_tax_region_parent_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tax_region
    ADD CONSTRAINT "FK_tax_region_parent_id" FOREIGN KEY (parent_id) REFERENCES public.tax_region(id) ON DELETE CASCADE;


--
-- Name: tax_region FK_tax_region_provider_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tax_region
    ADD CONSTRAINT "FK_tax_region_provider_id" FOREIGN KEY (provider_id) REFERENCES public.tax_provider(id) ON DELETE SET NULL;


--
-- Name: application_method_buy_rules application_method_buy_rules_application_method_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.application_method_buy_rules
    ADD CONSTRAINT application_method_buy_rules_application_method_id_foreign FOREIGN KEY (application_method_id) REFERENCES public.promotion_application_method(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: application_method_buy_rules application_method_buy_rules_promotion_rule_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.application_method_buy_rules
    ADD CONSTRAINT application_method_buy_rules_promotion_rule_id_foreign FOREIGN KEY (promotion_rule_id) REFERENCES public.promotion_rule(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: application_method_target_rules application_method_target_rules_application_method_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.application_method_target_rules
    ADD CONSTRAINT application_method_target_rules_application_method_id_foreign FOREIGN KEY (application_method_id) REFERENCES public.promotion_application_method(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: application_method_target_rules application_method_target_rules_promotion_rule_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.application_method_target_rules
    ADD CONSTRAINT application_method_target_rules_promotion_rule_id_foreign FOREIGN KEY (promotion_rule_id) REFERENCES public.promotion_rule(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: capture capture_payment_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.capture
    ADD CONSTRAINT capture_payment_id_foreign FOREIGN KEY (payment_id) REFERENCES public.payment(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: cart cart_billing_address_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart
    ADD CONSTRAINT cart_billing_address_id_foreign FOREIGN KEY (billing_address_id) REFERENCES public.cart_address(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: cart_line_item_adjustment cart_line_item_adjustment_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_line_item_adjustment
    ADD CONSTRAINT cart_line_item_adjustment_item_id_foreign FOREIGN KEY (item_id) REFERENCES public.cart_line_item(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: cart_line_item cart_line_item_cart_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_line_item
    ADD CONSTRAINT cart_line_item_cart_id_foreign FOREIGN KEY (cart_id) REFERENCES public.cart(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: cart_line_item_tax_line cart_line_item_tax_line_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_line_item_tax_line
    ADD CONSTRAINT cart_line_item_tax_line_item_id_foreign FOREIGN KEY (item_id) REFERENCES public.cart_line_item(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: cart cart_shipping_address_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart
    ADD CONSTRAINT cart_shipping_address_id_foreign FOREIGN KEY (shipping_address_id) REFERENCES public.cart_address(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: cart_shipping_method_adjustment cart_shipping_method_adjustment_shipping_method_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_shipping_method_adjustment
    ADD CONSTRAINT cart_shipping_method_adjustment_shipping_method_id_foreign FOREIGN KEY (shipping_method_id) REFERENCES public.cart_shipping_method(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: cart_shipping_method cart_shipping_method_cart_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_shipping_method
    ADD CONSTRAINT cart_shipping_method_cart_id_foreign FOREIGN KEY (cart_id) REFERENCES public.cart(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: cart_shipping_method_tax_line cart_shipping_method_tax_line_shipping_method_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cart_shipping_method_tax_line
    ADD CONSTRAINT cart_shipping_method_tax_line_shipping_method_id_foreign FOREIGN KEY (shipping_method_id) REFERENCES public.cart_shipping_method(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: credit_line credit_line_cart_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.credit_line
    ADD CONSTRAINT credit_line_cart_id_foreign FOREIGN KEY (cart_id) REFERENCES public.cart(id) ON UPDATE CASCADE;


--
-- Name: customer_address customer_address_customer_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_address
    ADD CONSTRAINT customer_address_customer_id_foreign FOREIGN KEY (customer_id) REFERENCES public.customer(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: customer_group_customer customer_group_customer_customer_group_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_group_customer
    ADD CONSTRAINT customer_group_customer_customer_group_id_foreign FOREIGN KEY (customer_group_id) REFERENCES public.customer_group(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: customer_group_customer customer_group_customer_customer_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.customer_group_customer
    ADD CONSTRAINT customer_group_customer_customer_id_foreign FOREIGN KEY (customer_id) REFERENCES public.customer(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: fulfillment fulfillment_delivery_address_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment
    ADD CONSTRAINT fulfillment_delivery_address_id_foreign FOREIGN KEY (delivery_address_id) REFERENCES public.fulfillment_address(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: fulfillment_item fulfillment_item_fulfillment_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment_item
    ADD CONSTRAINT fulfillment_item_fulfillment_id_foreign FOREIGN KEY (fulfillment_id) REFERENCES public.fulfillment(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: fulfillment_label fulfillment_label_fulfillment_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment_label
    ADD CONSTRAINT fulfillment_label_fulfillment_id_foreign FOREIGN KEY (fulfillment_id) REFERENCES public.fulfillment(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: fulfillment fulfillment_provider_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment
    ADD CONSTRAINT fulfillment_provider_id_foreign FOREIGN KEY (provider_id) REFERENCES public.fulfillment_provider(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: fulfillment fulfillment_shipping_option_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fulfillment
    ADD CONSTRAINT fulfillment_shipping_option_id_foreign FOREIGN KEY (shipping_option_id) REFERENCES public.shipping_option(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: geo_zone geo_zone_service_zone_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.geo_zone
    ADD CONSTRAINT geo_zone_service_zone_id_foreign FOREIGN KEY (service_zone_id) REFERENCES public.service_zone(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: image image_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.image
    ADD CONSTRAINT image_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.product(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: inventory_level inventory_level_inventory_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.inventory_level
    ADD CONSTRAINT inventory_level_inventory_item_id_foreign FOREIGN KEY (inventory_item_id) REFERENCES public.inventory_item(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: notification notification_provider_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notification
    ADD CONSTRAINT notification_provider_id_foreign FOREIGN KEY (provider_id) REFERENCES public.notification_provider(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: order order_billing_address_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."order"
    ADD CONSTRAINT order_billing_address_id_foreign FOREIGN KEY (billing_address_id) REFERENCES public.order_address(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_change_action order_change_action_order_change_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_change_action
    ADD CONSTRAINT order_change_action_order_change_id_foreign FOREIGN KEY (order_change_id) REFERENCES public.order_change(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_change order_change_order_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_change
    ADD CONSTRAINT order_change_order_id_foreign FOREIGN KEY (order_id) REFERENCES public."order"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_credit_line order_credit_line_order_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_credit_line
    ADD CONSTRAINT order_credit_line_order_id_foreign FOREIGN KEY (order_id) REFERENCES public."order"(id) ON UPDATE CASCADE;


--
-- Name: order_item order_item_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT order_item_item_id_foreign FOREIGN KEY (item_id) REFERENCES public.order_line_item(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_item order_item_order_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT order_item_order_id_foreign FOREIGN KEY (order_id) REFERENCES public."order"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_line_item_adjustment order_line_item_adjustment_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_line_item_adjustment
    ADD CONSTRAINT order_line_item_adjustment_item_id_foreign FOREIGN KEY (item_id) REFERENCES public.order_line_item(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_line_item_tax_line order_line_item_tax_line_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_line_item_tax_line
    ADD CONSTRAINT order_line_item_tax_line_item_id_foreign FOREIGN KEY (item_id) REFERENCES public.order_line_item(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_line_item order_line_item_totals_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_line_item
    ADD CONSTRAINT order_line_item_totals_id_foreign FOREIGN KEY (totals_id) REFERENCES public.order_item(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order order_shipping_address_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public."order"
    ADD CONSTRAINT order_shipping_address_id_foreign FOREIGN KEY (shipping_address_id) REFERENCES public.order_address(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_shipping_method_adjustment order_shipping_method_adjustment_shipping_method_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_shipping_method_adjustment
    ADD CONSTRAINT order_shipping_method_adjustment_shipping_method_id_foreign FOREIGN KEY (shipping_method_id) REFERENCES public.order_shipping_method(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_shipping_method_tax_line order_shipping_method_tax_line_shipping_method_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_shipping_method_tax_line
    ADD CONSTRAINT order_shipping_method_tax_line_shipping_method_id_foreign FOREIGN KEY (shipping_method_id) REFERENCES public.order_shipping_method(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_shipping order_shipping_order_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_shipping
    ADD CONSTRAINT order_shipping_order_id_foreign FOREIGN KEY (order_id) REFERENCES public."order"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_transaction order_transaction_order_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_transaction
    ADD CONSTRAINT order_transaction_order_id_foreign FOREIGN KEY (order_id) REFERENCES public."order"(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: payment_collection_payment_providers payment_collection_payment_providers_payment_col_aa276_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_collection_payment_providers
    ADD CONSTRAINT payment_collection_payment_providers_payment_col_aa276_foreign FOREIGN KEY (payment_collection_id) REFERENCES public.payment_collection(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: payment_collection_payment_providers payment_collection_payment_providers_payment_pro_2d555_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_collection_payment_providers
    ADD CONSTRAINT payment_collection_payment_providers_payment_pro_2d555_foreign FOREIGN KEY (payment_provider_id) REFERENCES public.payment_provider(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: payment payment_payment_collection_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment
    ADD CONSTRAINT payment_payment_collection_id_foreign FOREIGN KEY (payment_collection_id) REFERENCES public.payment_collection(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: payment_session payment_session_payment_collection_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_session
    ADD CONSTRAINT payment_session_payment_collection_id_foreign FOREIGN KEY (payment_collection_id) REFERENCES public.payment_collection(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: price_list_rule price_list_rule_price_list_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_list_rule
    ADD CONSTRAINT price_list_rule_price_list_id_foreign FOREIGN KEY (price_list_id) REFERENCES public.price_list(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: price price_price_list_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price
    ADD CONSTRAINT price_price_list_id_foreign FOREIGN KEY (price_list_id) REFERENCES public.price_list(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: price price_price_set_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price
    ADD CONSTRAINT price_price_set_id_foreign FOREIGN KEY (price_set_id) REFERENCES public.price_set(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: price_rule price_rule_price_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.price_rule
    ADD CONSTRAINT price_rule_price_id_foreign FOREIGN KEY (price_id) REFERENCES public.price(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_category product_category_parent_category_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_category
    ADD CONSTRAINT product_category_parent_category_id_foreign FOREIGN KEY (parent_category_id) REFERENCES public.product_category(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_category_product product_category_product_product_category_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_category_product
    ADD CONSTRAINT product_category_product_product_category_id_foreign FOREIGN KEY (product_category_id) REFERENCES public.product_category(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_category_product product_category_product_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_category_product
    ADD CONSTRAINT product_category_product_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.product(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product product_collection_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_collection_id_foreign FOREIGN KEY (collection_id) REFERENCES public.product_collection(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: product_option product_option_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_option
    ADD CONSTRAINT product_option_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.product(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_option_value product_option_value_option_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_option_value
    ADD CONSTRAINT product_option_value_option_id_foreign FOREIGN KEY (option_id) REFERENCES public.product_option(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_tags product_tags_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_tags
    ADD CONSTRAINT product_tags_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.product(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_tags product_tags_product_tag_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_tags
    ADD CONSTRAINT product_tags_product_tag_id_foreign FOREIGN KEY (product_tag_id) REFERENCES public.product_tag(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product product_type_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_type_id_foreign FOREIGN KEY (type_id) REFERENCES public.product_type(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: product_variant_option product_variant_option_option_value_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_variant_option
    ADD CONSTRAINT product_variant_option_option_value_id_foreign FOREIGN KEY (option_value_id) REFERENCES public.product_option_value(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_variant_option product_variant_option_variant_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_variant_option
    ADD CONSTRAINT product_variant_option_variant_id_foreign FOREIGN KEY (variant_id) REFERENCES public.product_variant(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: product_variant product_variant_product_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_variant
    ADD CONSTRAINT product_variant_product_id_foreign FOREIGN KEY (product_id) REFERENCES public.product(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: promotion_application_method promotion_application_method_promotion_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_application_method
    ADD CONSTRAINT promotion_application_method_promotion_id_foreign FOREIGN KEY (promotion_id) REFERENCES public.promotion(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: promotion_campaign_budget promotion_campaign_budget_campaign_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_campaign_budget
    ADD CONSTRAINT promotion_campaign_budget_campaign_id_foreign FOREIGN KEY (campaign_id) REFERENCES public.promotion_campaign(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: promotion promotion_campaign_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion
    ADD CONSTRAINT promotion_campaign_id_foreign FOREIGN KEY (campaign_id) REFERENCES public.promotion_campaign(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: promotion_promotion_rule promotion_promotion_rule_promotion_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_promotion_rule
    ADD CONSTRAINT promotion_promotion_rule_promotion_id_foreign FOREIGN KEY (promotion_id) REFERENCES public.promotion(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: promotion_promotion_rule promotion_promotion_rule_promotion_rule_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_promotion_rule
    ADD CONSTRAINT promotion_promotion_rule_promotion_rule_id_foreign FOREIGN KEY (promotion_rule_id) REFERENCES public.promotion_rule(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: promotion_rule_value promotion_rule_value_promotion_rule_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.promotion_rule_value
    ADD CONSTRAINT promotion_rule_value_promotion_rule_id_foreign FOREIGN KEY (promotion_rule_id) REFERENCES public.promotion_rule(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: provider_identity provider_identity_auth_identity_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.provider_identity
    ADD CONSTRAINT provider_identity_auth_identity_id_foreign FOREIGN KEY (auth_identity_id) REFERENCES public.auth_identity(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: refund refund_payment_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.refund
    ADD CONSTRAINT refund_payment_id_foreign FOREIGN KEY (payment_id) REFERENCES public.payment(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: region_country region_country_region_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.region_country
    ADD CONSTRAINT region_country_region_id_foreign FOREIGN KEY (region_id) REFERENCES public.region(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: reservation_item reservation_item_inventory_item_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reservation_item
    ADD CONSTRAINT reservation_item_inventory_item_id_foreign FOREIGN KEY (inventory_item_id) REFERENCES public.inventory_item(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: return_reason return_reason_parent_return_reason_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return_reason
    ADD CONSTRAINT return_reason_parent_return_reason_id_foreign FOREIGN KEY (parent_return_reason_id) REFERENCES public.return_reason(id);


--
-- Name: service_zone service_zone_fulfillment_set_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.service_zone
    ADD CONSTRAINT service_zone_fulfillment_set_id_foreign FOREIGN KEY (fulfillment_set_id) REFERENCES public.fulfillment_set(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: shipping_option shipping_option_provider_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_option
    ADD CONSTRAINT shipping_option_provider_id_foreign FOREIGN KEY (provider_id) REFERENCES public.fulfillment_provider(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: shipping_option_rule shipping_option_rule_shipping_option_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_option_rule
    ADD CONSTRAINT shipping_option_rule_shipping_option_id_foreign FOREIGN KEY (shipping_option_id) REFERENCES public.shipping_option(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: shipping_option shipping_option_service_zone_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_option
    ADD CONSTRAINT shipping_option_service_zone_id_foreign FOREIGN KEY (service_zone_id) REFERENCES public.service_zone(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: shipping_option shipping_option_shipping_option_type_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_option
    ADD CONSTRAINT shipping_option_shipping_option_type_id_foreign FOREIGN KEY (shipping_option_type_id) REFERENCES public.shipping_option_type(id) ON UPDATE CASCADE;


--
-- Name: shipping_option shipping_option_shipping_profile_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.shipping_option
    ADD CONSTRAINT shipping_option_shipping_profile_id_foreign FOREIGN KEY (shipping_profile_id) REFERENCES public.shipping_profile(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: stock_location stock_location_address_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_location
    ADD CONSTRAINT stock_location_address_id_foreign FOREIGN KEY (address_id) REFERENCES public.stock_location_address(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: store_currency store_currency_store_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.store_currency
    ADD CONSTRAINT store_currency_store_id_foreign FOREIGN KEY (store_id) REFERENCES public.store(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--


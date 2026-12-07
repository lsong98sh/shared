CREATE TABLE [bmepaymentsit_bmepaymentsit].[STAGING_payment_service_error_log] (
    [framework_source_name]       VARCHAR (8000) NULL,
    [framework_created_eid]       BIGINT         NULL,
    [framework_updated_eid]       BIGINT         NULL,
    [framework_updated_at]        DATETIME2 (6)  NULL,
    [__tag__:_pod_name_]          VARCHAR (8000) NULL,
    [__tag__:_image_name_]        VARCHAR (8000) NULL,
    [__pack_meta__]               VARCHAR (8000) NULL,
    [__time__]                    INT            NULL,
    [content]                     VARCHAR (8000) NULL,
    [__tag__:__user_defined_id__] VARCHAR (8000) NULL,
    [__tag__:__receive_time__]    INT            NULL,
    [__tag__:_node_name_]         VARCHAR (8000) NULL,
    [__source__]                  VARCHAR (8000) NULL,
    [__tag__:_namespace_]         VARCHAR (8000) NULL,
    [__tag__:_container_ip_]      VARCHAR (8000) NULL,
    [__tag__:appid]               VARCHAR (8000) NULL,
    [__tag__:__pack_id__]         VARCHAR (8000) NULL,
    [__tag__:__path__]            VARCHAR (8000) NULL,
    [__tag__:_node_ip_]           VARCHAR (8000) NULL,
    [__tag__:_pod_uid_]           VARCHAR (8000) NULL,
    [__topic__]                   VARCHAR (8000) NULL,
    [__tag__:__hostname__]        VARCHAR (8000) NULL,
    [__tag__:_container_name_]    VARCHAR (8000) NULL,
    [traceId]                     VARCHAR (8000) NULL,
    [logLevel]                    VARCHAR (8000) NULL,
    [logDatetime]                 DATETIME2 (6)  NULL
);


GO
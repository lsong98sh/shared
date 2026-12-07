CREATE TABLE [bme].[bronze_raw_bmeportalreact__bfm_serv_log] (
    [log_id]          DECIMAL (10)   NULL,
    [log_type]        VARCHAR (8000) NULL,
    [service_name]    VARCHAR (8000) NULL,
    [contact_channel] VARCHAR (8000) NULL,
    [log_date]        DATETIME2 (6)  NULL,
    [subs_id]         VARCHAR (8000) NULL,
    [cust_id]         VARCHAR (8000) NULL,
    [comments]        VARCHAR (8000) NULL,
    [event_src]       VARCHAR (8000) NULL,
    [event_type]      VARCHAR (8000) NULL,
    [event_code]      VARCHAR (8000) NULL,
    [party_type]      VARCHAR (8000) NULL,
    [party_code]      VARCHAR (8000) NULL,
    [party_name]      VARCHAR (8000) NULL,
    [party_id]        DECIMAL (9)    NULL,
    [part_id]         DECIMAL (6)    NULL,
    [menu_id]         DECIMAL (6)    NULL,
    [log_timestamp]   DECIMAL (15)   NULL,
    [src_ip]          VARCHAR (8000) NULL,
    [server_ip]       VARCHAR (8000) NULL,
    [url]             VARCHAR (8000) NULL,
    [menu_type]       VARCHAR (8000) NULL,
    [priv_name]       VARCHAR (8000) NULL,
    [is_success]      DECIMAL (10)   NULL,
    [during_time]     DECIMAL (10)   NULL,
    [online_time]     DECIMAL (10)   NULL,
    [last_oper_time]  DATETIME2 (6)  NULL,
    [sp_id]           DECIMAL (6)    NULL
);


GO
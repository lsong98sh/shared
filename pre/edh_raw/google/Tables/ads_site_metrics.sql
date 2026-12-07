CREATE TABLE [google].[ads_site_metrics] (
    [resource_name]        VARCHAR (8000) NULL,
    [ad_id]                BIGINT         NULL,
    [campaign_id]          BIGINT         NULL,
    [campaign]             VARCHAR (8000) NULL,
    [ad_group_id]          BIGINT         NULL,
    [ad_group]             VARCHAR (8000) NULL,
    [date]                 VARCHAR (8000) NULL,
    [network]              VARCHAR (8000) NULL,
    [month]                VARCHAR (8000) NULL,
    [week]                 VARCHAR (8000) NULL,
    [year]                 BIGINT         NULL,
    [impressions]          BIGINT         NULL,
    [clicks]               BIGINT         NULL,
    [bounce_rate]          FLOAT (53)     NULL,
    [percent_new_visitors] FLOAT (53)     NULL,
    [customer_id]          VARCHAR (8000) NULL,
    [account_name]         VARCHAR (8000) NULL
);


GO
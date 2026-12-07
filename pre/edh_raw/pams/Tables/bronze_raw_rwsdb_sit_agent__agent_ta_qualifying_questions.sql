CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_ta_qualifying_questions] (
    [ID]                       BIGINT         NULL,
    [ta_id]                    BIGINT         NULL,
    [top_nationalities]        VARCHAR (8000) NULL,
    [contract_product]         VARCHAR (8000) NULL,
    [rws_hotel_volume]         VARCHAR (8000) NULL,
    [other_hotel_volume]       VARCHAR (8000) NULL,
    [rws_attractions_volume]   VARCHAR (8000) NULL,
    [other_attractions_volume] VARCHAR (8000) NULL,
    [create_time]              DATETIME2 (6)  NULL,
    [update_time]              DATETIME2 (6)  NULL
);


GO
CREATE TABLE [simphony].[reference_versions] (
    [endpoint]           VARCHAR (8000) NULL,
    [org_identifier]     VARCHAR (8000) NULL,
    [loc_ref]            VARCHAR (8000) NULL,
    [record_key]         VARCHAR (8000) NULL,
    [raw_json]           VARCHAR (8000) NULL,
    [source_updated_utc] DATETIME2 (6)  NULL,
    [extracted_at_utc]   DATETIME2 (6)  NULL,
    [source_file]        VARCHAR (8000) NULL,
    [version_key]        VARCHAR (8000) NULL
);


GO
CREATE TABLE audit_log (
    -- Record
    event_id        uuid        PRIMARY KEY,    -- UUIDv7, Deduplication
    schema_version  smallint    NOT NULL DEFAULT 1,
    tenant_id       text        NOT NULL,       -- 租戶隔離

    -- When
    occurred_at     timestamptz NOT NULL,
    recorded_at     timestamptz NOT NULL DEFAULT now(),

    -- Who
    actor_type      text        NOT NULL,
    actor_id        text,       -- 匿名時為 NULL，如登入失敗
    on_behalf_of_id text,       -- 代為操作的 Actor ID
    actor_snapshot  jsonb,      -- actor 資訊快照，避免 actor 被刪除後無法追蹤

    -- What
    action          text        NOT NULL,
    target_type     text        NOT NULL,
    target_id       text,       -- 無單一對象時為 NULL，如批次匯出
    outcome         text        NOT NULL
                    CHECK (outcome IN ('success', 'denied', 'failure')),
    error_code      text,

    -- Where
    ip              inet,
    user_agent      text,
    source          text        NOT NULL,
    request_id      text,

    -- Why
    reason_type     text,
    reason_ref      text,

    changes         jsonb       NOT NULL DEFAULT '{}'::jsonb,  -- 變更內容，避免 target 被刪除後無法追蹤
    metadata        jsonb
);

-- 某人做過什麼
CREATE INDEX ON audit_log (tenant_id, actor_id, occurred_at DESC);
-- 某筆資料被誰動過
CREATE INDEX ON audit_log (tenant_id, target_type, target_id, occurred_at DESC);
-- 某類操作何時發生
CREATE INDEX ON audit_log (tenant_id, action, occurred_at DESC);

REVOKE ALL ON audit_log FROM PUBLIC;
GRANT INSERT ON audit_log TO app_writer;
GRANT SELECT ON audit_log TO audit_reader;
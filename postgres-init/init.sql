CREATE DATABASE resource_groups;
\c resource_groups;

CREATE TABLE resource_groups_global_properties (
    name VARCHAR(128) NOT NULL PRIMARY KEY,
    value VARCHAR(512) NULL,
    CHECK (name IN ('cpu_quota_period'))
);

CREATE TABLE resource_groups (
    resource_group_id BIGINT NOT NULL PRIMARY KEY,
    name VARCHAR(250) NOT NULL,
    soft_memory_limit VARCHAR(128) NOT NULL,
    max_queued INT NOT NULL,
    soft_concurrency_limit INT NULL,
    hard_concurrency_limit INT NOT NULL,
    scheduling_policy VARCHAR(128) NULL,
    scheduling_weight INT NULL,
    jmx_export BOOLEAN NULL,
    soft_cpu_limit VARCHAR(128) NULL,
    hard_cpu_limit VARCHAR(128) NULL,
    parent BIGINT NULL REFERENCES resource_groups (resource_group_id),
    environment VARCHAR(128) NULL,
    CONSTRAINT unique_name_env UNIQUE (name, environment)
);

CREATE TABLE selectors (
    resource_group_id BIGINT NOT NULL REFERENCES resource_groups (resource_group_id),
    priority BIGINT NOT NULL,
    user_regex VARCHAR(512) NULL,
    source_regex VARCHAR(512) NULL,
    query_type VARCHAR(512) NULL,
    client_tags VARCHAR(512) NULL,
    selector_resource_estimate VARCHAR(1024) NULL
);

-- Roots
INSERT INTO resource_groups (resource_group_id, name, soft_memory_limit, max_queued, hard_concurrency_limit, scheduling_policy, environment, jmx_export) VALUES
(1, 'group1', '100%', 100, 100, 'weighted', 'docker', true),
(2, 'group2', '100%', 100, 100, 'weighted', 'docker', true);

-- Group1 children
INSERT INTO resource_groups (resource_group_id, name, soft_memory_limit, max_queued, hard_concurrency_limit, parent, environment, jmx_export) VALUES
(11, 'child1', '50%', 100, 10, 1, 'docker', true),
(12, 'child2', '50%', 100, 10, 1, 'docker', true),
(13, 'adhoc', '10%', 100, 10, 1, 'docker', true);

-- Group1.child1 children
INSERT INTO resource_groups (resource_group_id, name, soft_memory_limit, max_queued, hard_concurrency_limit, parent, environment, jmx_export) VALUES
(111, 'grandchild3', '100%', 100, 10, 11, 'docker', true);

-- Group2 children
INSERT INTO resource_groups (resource_group_id, name, soft_memory_limit, max_queued, hard_concurrency_limit, parent, environment, jmx_export) VALUES
(21, 'childA', '100%', 100, 10, 2, 'docker', true),
(23, 'adhoc2', '10%', 100, 10, 2, 'docker', true);

-- Selectors
-- Matches if client tags contain 'tag_g1_c1_gc3'
INSERT INTO selectors (resource_group_id, priority, client_tags) VALUES
(111, 100, '["tag_g1_c1_gc3"]'), 
(12, 90, '["tag_g1_c2"]'),
(21, 80, '["tag_g2_cA"]'),
(11, 70, '["tag_g1_c1"]'),
(1, 60, '["tag_g1"]'),
(2, 60, '["tag_g2"]');

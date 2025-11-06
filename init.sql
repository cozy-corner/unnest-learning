-- PostgreSQL UNNEST 学習用の初期データ作成スクリプト

-- データベースの準備
\echo '========================================='
\echo 'UNNEST 学習プロジェクト - 初期化開始'
\echo '========================================='
\echo ''

-- 1. 社員テーブル（スキル配列を持つ）
DROP TABLE IF EXISTS employees CASCADE;
CREATE TABLE employees (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    department VARCHAR(50),
    skills TEXT[],  -- スキルの配列
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. プロジェクトテーブル（メンバーID配列を持つ）
DROP TABLE IF EXISTS projects CASCADE;
CREATE TABLE projects (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    member_ids INTEGER[],  -- 参加メンバーのID配列
    tags TEXT[],  -- プロジェクトタグの配列
    start_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. イベントログテーブル（複数のタグを持つ）
DROP TABLE IF EXISTS event_logs CASCADE;
CREATE TABLE event_logs (
    id SERIAL PRIMARY KEY,
    event_name VARCHAR(100) NOT NULL,
    user_ids INTEGER[],  -- 参加ユーザーID配列
    timestamps TIMESTAMP[],  -- イベントの各段階のタイムスタンプ
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

\echo 'テーブル作成完了'
\echo ''

-- サンプルデータの投入
\echo 'サンプルデータ投入中...'
\echo ''

-- 社員データ
INSERT INTO employees (name, department, skills) VALUES
    ('田中太郎', '開発部', ARRAY['Python', 'JavaScript', 'SQL']),
    ('佐藤花子', '開発部', ARRAY['Java', 'SQL', 'Docker']),
    ('鈴木一郎', 'データ分析部', ARRAY['Python', 'R', 'SQL', 'Tableau']),
    ('高橋美咲', 'インフラ部', ARRAY['Docker', 'Kubernetes', 'AWS']),
    ('伊藤健太', '開発部', ARRAY['Go', 'PostgreSQL', 'Redis']),
    ('渡辺さくら', 'データ分析部', ARRAY['Python', 'SQL', 'PowerBI']),
    ('山本翔太', 'インフラ部', ARRAY['Terraform', 'AWS', 'GCP']),
    ('中村葵', '開発部', ARRAY['TypeScript', 'React', 'Node.js']);

-- プロジェクトデータ
INSERT INTO projects (name, member_ids, tags, start_date) VALUES
    ('新ECサイト構築', ARRAY[1, 2, 4], ARRAY['web', 'ecommerce', 'frontend'], '2024-01-15'),
    ('データ分析基盤構築', ARRAY[3, 5, 6], ARRAY['data', 'analytics', 'infrastructure'], '2024-02-01'),
    ('社内システム刷新', ARRAY[2, 5, 7, 8], ARRAY['internal', 'modernization', 'cloud'], '2024-03-10'),
    ('モバイルアプリ開発', ARRAY[1, 8], ARRAY['mobile', 'app', 'frontend'], '2024-04-01'),
    ('インフラ自動化', ARRAY[4, 7], ARRAY['infrastructure', 'automation', 'devops'], '2024-05-15');

-- イベントログデータ
INSERT INTO event_logs (event_name, user_ids, timestamps) VALUES
    ('システムメンテナンス', ARRAY[1, 2, 5],
     ARRAY['2024-01-10 09:00:00', '2024-01-10 12:00:00', '2024-01-10 15:00:00']::TIMESTAMP[]),
    ('製品リリース', ARRAY[1, 2, 3, 4, 5],
     ARRAY['2024-02-01 10:00:00', '2024-02-01 14:00:00']::TIMESTAMP[]),
    ('セキュリティ監査', ARRAY[4, 7],
     ARRAY['2024-03-15 09:00:00', '2024-03-15 18:00:00']::TIMESTAMP[]);

-- HR简历管理工具 - Supabase数据库表创建SQL
-- 请在Supabase后台的SQL Editor中执行以下语句

-- 1. 创建resumes表
CREATE TABLE IF NOT EXISTS resumes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    age INTEGER,
    gender TEXT,
    education TEXT,
    experience JSONB DEFAULT '[]',
    hr_name TEXT NOT NULL,
    position TEXT,
    tags JSONB DEFAULT '[]',
    status TEXT DEFAULT '待沟通',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. 启用RLS (行级安全策略)
ALTER TABLE resumes ENABLE ROW LEVEL SECURITY;

-- 3. 创建访问策略（允许所有人读写）
CREATE POLICY "允许所有人插入" ON resumes FOR INSERT WITH CHECK (true);
CREATE POLICY "允许所有人更新" ON resumes FOR UPDATE USING (true);
CREATE POLICY "允许所有人删除" ON resumes FOR DELETE USING (true);
CREATE POLICY "允许所有人读取" ON resumes FOR SELECT USING (true);

-- 4. 创建自动更新updated_at的触发器
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS update_resumes_updated_at ON resumes;
CREATE TRIGGER update_resumes_updated_at
    BEFORE UPDATE ON resumes
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- 5. 创建一个索引以提高查询性能
CREATE INDEX IF NOT EXISTS idx_resumes_hr_name ON resumes(hr_name);
CREATE INDEX IF NOT EXISTS idx_resumes_position ON resumes(position);
CREATE INDEX IF NOT EXISTS idx_resumes_created_at ON resumes(created_at DESC);

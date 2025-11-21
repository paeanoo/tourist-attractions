/**
 * 使用 Supabase Admin API 删除用户的脚本
 * 
 * 这个脚本会：
 * 1. 先删除 public schema 中的所有相关数据
 * 2. 然后使用 Admin API 删除 auth.users 中的用户
 * 
 * 使用方法：
 * 1. 安装依赖：npm install @supabase/supabase-js dotenv
 * 2. 设置环境变量：
 *    - SUPABASE_URL: 你的 Supabase 项目 URL
 *    - SUPABASE_SERVICE_ROLE_KEY: 你的 Supabase Service Role Key（在 Settings > API 中）
 * 3. 运行：node scripts/delete-user.js <user-id>
 */

require('dotenv').config();
const { createClient } = require('@supabase/supabase-js');

const supabaseUrl = process.env.SUPABASE_URL;
const supabaseServiceKey = process.env.SUPABASE_SERVICE_ROLE_KEY;

if (!supabaseUrl || !supabaseServiceKey) {
  console.error('❌ 错误：请设置 SUPABASE_URL 和 SUPABASE_SERVICE_ROLE_KEY 环境变量');
  console.error('   在 .env 文件中添加：');
  console.error('   SUPABASE_URL=https://your-project.supabase.co');
  console.error('   SUPABASE_SERVICE_ROLE_KEY=your-service-role-key');
  process.exit(1);
}

const supabase = createClient(supabaseUrl, supabaseServiceKey, {
  auth: {
    autoRefreshToken: false,
    persistSession: false
  }
});

async function deleteUser(userId) {
  try {
    console.log(`\n🔍 开始删除用户: ${userId}\n`);

    // 步骤 1: 获取用户信息
    const { data: user, error: userError } = await supabase.auth.admin.getUserById(userId);
    
    if (userError) {
      console.error('❌ 获取用户信息失败:', userError.message);
      return;
    }
    
    if (!user.user) {
      console.error('❌ 用户不存在');
      return;
    }
    
    console.log(`📧 用户邮箱: ${user.user.email}`);
    console.log(`📅 创建时间: ${user.user.created_at}\n`);

    // 步骤 2: 删除 public schema 中的数据（使用 SQL 函数）
    console.log('🗑️  删除 public schema 中的相关数据...');
    
    const { data: deleteData, error: deleteError } = await supabase.rpc(
      'delete_user_data_completely',
      { user_id_to_delete: userId }
    );
    
    if (deleteError) {
      console.error('⚠️  删除 public schema 数据时出错:', deleteError.message);
      console.log('   继续尝试删除 auth.users...');
    } else {
      console.log('✅ 已删除 public schema 中的相关数据');
    }

    // 步骤 3: 删除 auth.users 中的用户
    console.log('\n🗑️  删除 auth.users 中的用户...');
    
    const { data: deleteUserData, error: deleteUserError } = await supabase.auth.admin.deleteUser(userId);
    
    if (deleteUserError) {
      console.error('❌ 删除用户失败:', deleteUserError.message);
      console.error('\n可能的原因：');
      console.error('1. RLS 策略仍然阻止删除');
      console.error('2. 外键约束未设置为 CASCADE');
      console.error('3. 有其他表引用了用户数据');
      console.error('\n建议：');
      console.error('1. 运行 docs/fix-user-deletion-final.sql 修复所有问题');
      console.error('2. 或者手动删除所有相关数据后再删除用户');
      return;
    }
    
    console.log('✅ 用户删除成功！\n');
    
  } catch (error) {
    console.error('❌ 发生错误:', error.message);
    console.error(error);
  }
}

// 从命令行参数获取用户 ID
const userId = process.argv[2];

if (!userId) {
  console.error('❌ 错误：请提供用户 ID');
  console.error('   使用方法: node scripts/delete-user.js <user-id>');
  console.error('   示例: node scripts/delete-user.js 123e4567-e89b-12d3-a456-426614174000');
  process.exit(1);
}

// 执行删除
deleteUser(userId);


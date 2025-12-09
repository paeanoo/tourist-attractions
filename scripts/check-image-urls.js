import https from 'https';
import http from 'http';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

// 从SQL文件中提取所有图片URL
function extractUrlsFromSQL(filePath) {
  const content = fs.readFileSync(filePath, 'utf-8');
  const urlRegex = /'https?:\/\/[^']+'/g;
  const matches = content.match(urlRegex) || [];
  return matches.map(url => url.replace(/'/g, ''));
}

// 检查单个URL是否可访问
function checkUrl(url) {
  return new Promise((resolve) => {
    const urlObj = new URL(url);
    const client = urlObj.protocol === 'https:' ? https : http;
    
    const options = {
      hostname: urlObj.hostname,
      path: urlObj.pathname + urlObj.search,
      method: 'HEAD',
      timeout: 5000,
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
      }
    };

    const req = client.request(options, (res) => {
      resolve({
        url,
        status: res.statusCode,
        valid: res.statusCode >= 200 && res.statusCode < 400
      });
      res.destroy();
    });

    req.on('error', (error) => {
      resolve({
        url,
        status: 'ERROR',
        valid: false,
        error: error.message
      });
    });

    req.on('timeout', () => {
      req.destroy();
      resolve({
        url,
        status: 'TIMEOUT',
        valid: false,
        error: 'Request timeout'
      });
    });

    req.end();
  });
}

// 主函数
async function main() {
  const sqlFiles = [
    path.join(__dirname, '../docs/home-content.sql'),
    path.join(__dirname, '../docs/landmarks-cn-data.sql')
  ];

  const allUrls = [];
  
  console.log('提取SQL文件中的图片URL...\n');
  
  sqlFiles.forEach(file => {
    if (fs.existsSync(file)) {
      const urls = extractUrlsFromSQL(file);
      console.log(`${path.basename(file)}: 找到 ${urls.length} 个URL`);
      allUrls.push(...urls.map(url => ({ url, file: path.basename(file) })));
    }
  });

  console.log(`\n总共找到 ${allUrls.length} 个URL，开始检查...\n`);

  const results = {
    valid: [],
    invalid: []
  };

  // 检查每个URL（限制并发数）
  const batchSize = 5;
  for (let i = 0; i < allUrls.length; i += batchSize) {
    const batch = allUrls.slice(i, i + batchSize);
    const promises = batch.map(({ url }) => checkUrl(url));
    const batchResults = await Promise.all(promises);
    
    batchResults.forEach((result, idx) => {
      const item = {
        ...result,
        file: batch[idx].file
      };
      
      if (result.valid) {
        results.valid.push(item);
        process.stdout.write('✓');
      } else {
        results.invalid.push(item);
        process.stdout.write('✗');
      }
    });
    
    // 添加延迟避免请求过快
    if (i + batchSize < allUrls.length) {
      await new Promise(resolve => setTimeout(resolve, 200));
    }
  }

  console.log('\n\n=== 检查结果 ===\n');
  console.log(`有效: ${results.valid.length} 个`);
  console.log(`失效: ${results.invalid.length} 个\n`);

  if (results.invalid.length > 0) {
    console.log('=== 失效的图片URL ===\n');
    results.invalid.forEach((item, idx) => {
      console.log(`${idx + 1}. [${item.file}]`);
      console.log(`   URL: ${item.url}`);
      console.log(`   状态: ${item.status}`);
      if (item.error) {
        console.log(`   错误: ${item.error}`);
      }
      console.log('');
    });
  }

  // 保存结果到文件
  const reportPath = path.join(__dirname, '../docs/broken-image-urls-report.json');
  fs.writeFileSync(reportPath, JSON.stringify({
    checkedAt: new Date().toISOString(),
    total: allUrls.length,
    valid: results.valid.length,
    invalid: results.invalid.length,
    invalidUrls: results.invalid
  }, null, 2));
  
  console.log(`\n详细报告已保存到: ${reportPath}`);
}

main().catch(console.error);


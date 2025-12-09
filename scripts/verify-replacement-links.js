import https from 'https';
import http from 'http';

// 需要验证的替代链接
const replacementLinks = [
  {
    name: '首页英雄图片',
    url: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?auto=format&fit=crop&w=1600&q=80',
    alternatives: [
      'https://images.unsplash.com/photo-1464822759844-d150ad6d0e9c?auto=format&fit=crop&w=1600&q=80',
      'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1600&q=80'
    ]
  },
  {
    name: '山海云开 (黄山)',
    url: 'https://images.unsplash.com/photo-1508804185872-d7badad00f7d?auto=format&fit=crop&w=1200&q=80',
    alternatives: [
      'https://images.unsplash.com/photo-1511497584788-876760111969?auto=format&fit=crop&w=1200&q=80',
      'https://images.pexels.com/photos/417074/pexels-photo-417074.jpeg?auto=compress&cs=tinysrgb&w=1200'
    ]
  },
  {
    name: '天坛公园',
    url: 'https://images.unsplash.com/photo-1547036967-23d11aacaee0?auto=format&fit=crop&w=1200&q=80',
    alternatives: [
      'https://images.unsplash.com/photo-1515542622106-78bda8ba0e5b?auto=format&fit=crop&w=1200&q=80',
      'https://images.pexels.com/photos/2506923/pexels-photo-2506923.jpeg?auto=compress&cs=tinysrgb&w=1200'
    ]
  },
  {
    name: '承德避暑山庄',
    url: 'https://images.unsplash.com/photo-1547036967-23d11aacaee0?auto=format&fit=crop&w=1200&q=80',
    alternatives: [
      'https://images.unsplash.com/photo-1515542622106-78bda8ba0e5b?auto=format&fit=crop&w=1200&q=80'
    ]
  },
  {
    name: '云冈石窟',
    url: 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/90/Yungang_Grottoes_%2828498548881%29.jpg/800px-Yungang_Grottoes_%2828498548881%29.jpg',
    alternatives: [
      'https://images.unsplash.com/photo-1547036967-23d11aacaee0?auto=format&fit=crop&w=1200&q=80'
    ]
  },
  {
    name: '大梅沙海滨公园',
    url: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80',
    alternatives: [
      'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?auto=format&fit=crop&w=1200&q=80',
      'https://images.pexels.com/photos/417074/pexels-photo-417074.jpeg?auto=compress&cs=tinysrgb&w=1200'
    ]
  },
  {
    name: '少林寺',
    url: 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/09/Shaolinsi.JPG/800px-Shaolinsi.JPG',
    alternatives: [
      'https://images.unsplash.com/photo-1547036967-23d11aacaee0?auto=format&fit=crop&w=1200&q=80'
    ]
  },
  {
    name: '莫高窟',
    url: 'https://images.unsplash.com/photo-1547036967-23d11aacaee0?auto=format&fit=crop&w=1200&q=80',
    alternatives: [
      'https://images.unsplash.com/photo-1515542622106-78bda8ba0e5b?auto=format&fit=crop&w=1200&q=80',
      'https://images.pexels.com/photos/2506923/pexels-photo-2506923.jpeg?auto=compress&cs=tinysrgb&w=1200'
    ]
  }
];

// 检查单个URL
function checkUrl(url) {
  return new Promise((resolve) => {
    try {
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
          valid: res.statusCode >= 200 && res.statusCode < 400,
          contentType: res.headers['content-type']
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
    } catch (error) {
      resolve({
        url,
        status: 'ERROR',
        valid: false,
        error: error.message
      });
    }
  });
}

// 主函数
async function main() {
  console.log('验证替代图片链接...\n');
  
  const results = [];
  
  for (const item of replacementLinks) {
    console.log(`检查: ${item.name}`);
    console.log(`  主链接: ${item.url}`);
    
    const mainResult = await checkUrl(item.url);
    const mainValid = mainResult.valid;
    
    if (mainValid) {
      console.log(`  ✓ 主链接可用 (状态: ${mainResult.status})`);
      results.push({
        name: item.name,
        primary: { url: item.url, valid: true, status: mainResult.status },
        alternatives: []
      });
    } else {
      console.log(`  ✗ 主链接不可用 (${mainResult.status})`);
      
      // 检查备用链接
      const altResults = [];
      for (const altUrl of item.alternatives) {
        const altResult = await checkUrl(altUrl);
        altResults.push({
          url: altUrl,
          valid: altResult.valid,
          status: altResult.status
        });
        
        if (altResult.valid) {
          console.log(`  ✓ 备用链接可用: ${altUrl.substring(0, 60)}... (状态: ${altResult.status})`);
        } else {
          console.log(`  ✗ 备用链接不可用: ${altUrl.substring(0, 60)}... (${altResult.status})`);
        }
      }
      
      const firstValid = altResults.find(r => r.valid);
      
      results.push({
        name: item.name,
        primary: { url: item.url, valid: false, status: mainResult.status },
        alternatives: altResults,
        recommended: firstValid ? firstValid.url : null
      });
    }
    
    console.log('');
    await new Promise(resolve => setTimeout(resolve, 300)); // 延迟避免请求过快
  }
  
  // 生成报告
  console.log('\n=== 验证结果总结 ===\n');
  
  const validCount = results.filter(r => r.primary.valid || r.recommended).length;
  const invalidCount = results.length - validCount;
  
  console.log(`总链接数: ${results.length}`);
  console.log(`可用链接: ${validCount}`);
  console.log(`需要替换: ${invalidCount}\n`);
  
  if (invalidCount > 0) {
    console.log('=== 需要手动处理的链接 ===\n');
    results.forEach(item => {
      if (!item.primary.valid && !item.recommended) {
        console.log(`${item.name}:`);
        console.log(`  主链接: ${item.primary.url}`);
        console.log(`  状态: ${item.primary.status}`);
        console.log('  所有备用链接均不可用，需要手动查找替代图片\n');
      }
    });
  }
  
  // 生成推荐的SQL更新语句
  console.log('\n=== 推荐的SQL更新语句 ===\n');
  results.forEach(item => {
    const urlToUse = item.primary.valid ? item.primary.url : item.recommended;
    if (urlToUse) {
      if (item.name.includes('首页英雄')) {
        console.log(`-- ${item.name}`);
        console.log(`UPDATE public.home_hero SET image_url = '${urlToUse}' WHERE image_url LIKE '%1441974231531%';`);
      } else if (item.name.includes('山海云开')) {
        console.log(`-- ${item.name}`);
        console.log(`UPDATE public.home_travel_collections SET image_url = '${urlToUse}' WHERE title = '山海云开';`);
      } else {
        const landmarkName = item.name.split(' ')[0].replace(/[()]/g, '');
        console.log(`-- ${item.name}`);
        console.log(`UPDATE public.landmarks SET image_url = '${urlToUse}' WHERE name = '${landmarkName}';`);
      }
      console.log('');
    }
  });
}

main().catch(console.error);


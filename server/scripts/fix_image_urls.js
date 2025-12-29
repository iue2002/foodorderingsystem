const { sequelize, Dish } = require('../models');

async function fixImageUrls() {
  try {
    console.log('开始修复图片 URL...');
    
    // 获取所有包含 http:// 或 https:// 的菜品
    const dishes = await Dish.findAll();
    let fixedCount = 0;
    
    for (const dish of dishes) {
      if (dish.image && typeof dish.image === 'string') {
        const originalImage = dish.image;
        let newImage = originalImage;
        
        // 如果是完整的 HTTP URL，提取相对路径
        if (originalImage.startsWith('http://') || originalImage.startsWith('https://')) {
          // 提取 /uploads/... 部分
          const uploadsIndex = originalImage.indexOf('/uploads/');
          if (uploadsIndex !== -1) {
            newImage = originalImage.substring(uploadsIndex);
            console.log(`菜品 ${dish.id} (${dish.name}): ${originalImage} -> ${newImage}`);
            dish.image = newImage;
            await dish.save();
            fixedCount++;
          }
        }
      }
    }
    
    console.log(`\n完成！共修复 ${fixedCount} 条记录`);
  } catch (error) {
    console.error('修复失败:', error);
  } finally {
    await sequelize.close();
  }
}

fixImageUrls();

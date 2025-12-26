const fs = require('fs');
const path = require('path');

/**
 * 删除服务器上的图片文件
 * @param {string} imageUrl - 图片URL，如 /uploads/dishes/xxx.jpg 或 http://ip:3000/uploads/dishes/xxx.jpg
 */
function deleteImage(imageUrl) {
  try {
    if (!imageUrl || typeof imageUrl !== 'string') {
      return;
    }

    console.log(`尝试删除图片: ${imageUrl}`);

    // 从完整URL中提取相对路径（如果有协议前缀）
    let imagePath = imageUrl;
    const protocolMatch = imageUrl.match(/https?:\/\/[^/]+(\/.+)/);
    if (protocolMatch) {
      imagePath = protocolMatch[1]; // 提取 /uploads/dishes/xxx.jpg 部分
    }

    // 提取文件路径部分
    const matches = imagePath.match(/\/uploads\/[^/]+\/[^/]+$/);
    if (!matches) {
      console.log('无法匹配图片路径格式');
      return;
    }

    const relativePath = matches[0];
    const absolutePath = path.join(__dirname, '..', relativePath);
    console.log(`完整文件路径: ${absolutePath}`);

    // 检查文件是否存在
    if (fs.existsSync(absolutePath)) {
      // 删除文件
      fs.unlinkSync(absolutePath);
      console.log(`✓ 已删除旧图片: ${absolutePath}`);
      return true;
    } else {
      console.log(`✗ 文件不存在: ${absolutePath}`);
      return false;
    }
  } catch (error) {
    console.error(`✗ 删除图片失败: ${imageUrl}`, error);
    return false;
  }
}

module.exports = { deleteImage };

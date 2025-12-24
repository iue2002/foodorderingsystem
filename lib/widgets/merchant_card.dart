import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme.dart';

class MerchantCard extends StatelessWidget {
  final int index;
  final VoidCallback onTap;

  const MerchantCard({super.key, required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // 模拟商家数据
    final merchantNames = [
      '川味小厨',
      '粤式茶餐厅',
      '日式料理',
      '韩式烤肉',
      '意大利餐厅',
      '美式快餐',
      '泰式餐厅',
      '法式餐厅',
      '新疆风味',
      '东北菜馆',
    ];

    final merchantData = merchantNames[index % merchantNames.length];

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: AppTheme.border, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 商家图片
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(12.r),
                      ),
                      color: AppTheme.background,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(12.r),
                      ),
                      child: Container(
                        color: AppTheme.primaryOrange.withOpacity(0.1),
                        child: Icon(
                          Icons.store,
                          size: 40.w,
                          color: AppTheme.primaryOrange,
                        ),
                      ),
                    ),
                  ),

                  // 营业状态标签
                  Positioned(
                    top: 8.h,
                    left: 8.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 6.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        '营业中',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 商家信息
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(8.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 商家名称
                    Text(
                      merchantData,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    SizedBox(height: 4.h),

                    // 评分
                    Row(
                      children: [
                        Icon(Icons.star, size: 12.w, color: Colors.orange),
                        SizedBox(width: 2.w),
                        Text(
                          '4.${8 + (index % 2)}',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppTheme.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          '月售${300 + index * 10}+',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 4.h),

                    // 配送信息
                    Row(
                      children: [
                        Text(
                          '起送¥20',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          '配送¥3',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${10 + index}分钟',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: AppTheme.primaryOrange,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

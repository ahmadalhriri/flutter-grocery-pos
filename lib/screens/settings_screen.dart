import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:grocery_pos/providers/app_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // إعدادات المتجر
          _buildSection(
            context,
            title: 'إعدادات المتجر',
            icon: Icons.store,
            children: [
              _buildStoreNameSetting(context),
              const SizedBox(height: 16),
              _buildCurrencySetting(context),
            ],
          ),

          const SizedBox(height: 24),

          // إعدادات التطبيق
          _buildSection(
            context,
            title: 'إعدادات التطبيق',
            icon: Icons.settings,
            children: [
              _buildThemeSetting(context),
              const SizedBox(height: 16),
              _buildAboutSection(context),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildStoreNameSetting(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'اسم المتجر',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              decoration: const InputDecoration(
                hintText: 'أدخل اسم المتجر',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.store),
              ),
              controller: TextEditingController(text: appProvider.storeName),
              onChanged: (value) {
                appProvider.setStoreName(value);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildCurrencySetting(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'العملة',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: appProvider.currency,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.attach_money),
              ),
              items: const [
                DropdownMenuItem(
                  value: '\$',
                  child: Text('دولار أمريكي (USD \$)'),
                ),
                DropdownMenuItem(value: '€', child: Text('يورو (EUR €)')),
                DropdownMenuItem(
                  value: '£',
                  child: Text('جنيه إسترليني (GBP £)'),
                ),
                DropdownMenuItem(value: '¥', child: Text('ين ياباني (JPY ¥)')),
                DropdownMenuItem(
                  value: '₹',
                  child: Text('روبية هندية (INR ₹)'),
                ),
                DropdownMenuItem(value: '₽', child: Text('روبل روسي (RUB ₽)')),
                DropdownMenuItem(
                  value: 'د.ك',
                  child: Text('دينار كويتي (KWD د.ك)'),
                ),
                DropdownMenuItem(
                  value: 'ر.س',
                  child: Text('ريال سعودي (SAR ر.س)'),
                ),
                DropdownMenuItem(
                  value: 'د.إ',
                  child: Text('درهم إماراتي (AED د.إ)'),
                ),
                DropdownMenuItem(
                  value: 'ل.س',
                  child: Text('ليرة سورية(SY ل.س)'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  appProvider.setCurrency(value);
                }
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildThemeSetting(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الثيم',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              child: SwitchListTile(
                title: const Text('الوضع الداكن'),
                subtitle: const Text('استخدام الثيم الداكن'),
                value: appProvider.isDarkMode,
                onChanged: (value) {
                  appProvider.toggleTheme();
                },
                secondary: Icon(
                  appProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'حول التطبيق',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.info),
            title: const Text('الإصدار'),
            subtitle: const Text('1.0.0'),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.description),
            title: const Text('الرخصة'),
            subtitle: const Text('رخصة MIT'),
            onTap: () {
              showLicensePage(context: context);
            },
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.help),
            title: const Text('المساعدة والدعم'),
            subtitle: const Text('الحصول على المساعدة والدعم'),
            onTap: () {
              _showHelpDialog(context);
            },
          ),
        ),
      ],
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('المساعدة والدعم'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'دليل مساعدة Grocery POS',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text(
                '1. إضافة المنتجات: انتقل إلى شاشة المنتجات واضغط + لإضافة منتجات جديدة',
              ),
              SizedBox(height: 8),
              Text(
                '2. بدء البيع: اضغط على "بيع جديد" في لوحة التحكم لبدء عملية بيع',
              ),
              SizedBox(height: 8),
              Text(
                '3. مسح الباركود: استخدم أيقونة الماسح الضوئي لمسح باركود المنتجات',
              ),
              SizedBox(height: 8),
              Text(
                '4. البحث عن المنتجات: استخدم أيقونة البحث للعثور على المنتجات يدويًا',
              ),
              SizedBox(height: 8),
              Text('5. عرض التقارير: تحقق من المبيعات والتقارير للتحليلات'),
              SizedBox(height: 16),
              Text('الميزات:', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('• مسح الباركود'),
              Text('• إدارة المنتجات'),
              Text('• تتبع المبيعات'),
              Text('• إدارة المخزون'),
              Text('• التقارير والتحليلات'),
              Text('• وضع داكن/فاتح'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }
}

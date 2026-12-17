import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vendoraappv1/features/auth/login_screen.dart';
import 'package:vendoraappv1/core/theme/app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int currentIndex = 0;
  final PageController pageController = PageController();

  final List<Map<String, String>> pages = [
    {
      "text": "نظام موثوق للمستودعات",
      "image": "assets/images/onboarding/page_1.png",
      "note": "مشتريات ومستودعات بلا هدر",
      "title": "إدارة ذكية للمخزون والمشتريات",
      "description": "تابع الكميات لحظة بلحظة أنشئ أوامر الشراء وأكد استلام البضائع بدقه بدون اخطاء.",
    },
    {
      "text": "ميزة رقم ٢",
      "image": "assets/images/onboarding/page_3.png",
      "note": "تحكّم كامل في حساباتك ومصروفاتك",
      "title": "نقطة بيع سريعة وفواتير فورية",
      "description": "أتمم عمليات البيع بسهولة، ادعم الدفع النقدي والبطاقات\n و أصدر فواتير دقيقة تخصم من المخزن تلقائيا.",
    },
    {
      "text": "الخطوة الأخيرة",
      "image": "assets/images/onboarding/page_2.png",
      "note": "الرقابة المالية والتشغيلية",
      "title": "صلاحيات محددة وتقارير شاملة",
      "description": "نظام متكامل يحدد مهام كل موظف تلقائيا ويوفر للادارة تقارير دقيقة للمبيعات والارباح والمرتجعات فى شاشاة واحدة.",
    },
  ];

  Future<void> _completeOnboarding() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenOnboarding', true);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final scale = width / 375;

    final theme = Theme.of(context);
    final Color brandBlue = theme.colorScheme.primary;
    final Color brandOrange = theme.colorScheme.tertiary;
    final Color primaryText =
        theme.textTheme.bodyLarge?.color ?? AppColors.primaryText;
    final Color secondaryText =
        theme.textTheme.bodyMedium?.color ?? AppColors.secondaryText;
    final Color mutedText =
        theme.textTheme.bodySmall?.color ?? AppColors.mutedText;
    final Color pillBg = AppColors.pillBg;
    final Color cardBg = theme.cardColor;
    final Color noteColor = AppColors.note;
    final Color inactiveIndicator = theme.dividerColor;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 20 * scale,
                  vertical: 15 * scale,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 14 * scale,
                          vertical: 8 * scale,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: pillBg,
                          border: Border.all(
                            color: inactiveIndicator.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8 * scale,
                              height: 8 * scale,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: brandOrange,
                              ),
                            ),
                            SizedBox(width: 8 * scale),
                            Flexible(
                              child: Text(
                                pages[currentIndex]['text']!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13 * scale,
                                  color: secondaryText,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: _completeOnboarding,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12 * scale,
                          vertical: 6 * scale,
                        ),
                        child: Text(
                          'تخطي',
                          style: TextStyle(
                            fontSize: 14 * scale,
                            fontWeight: FontWeight.bold,
                            color: secondaryText,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: pageController,
                  onPageChanged: (index) {
                    setState(() {
                      currentIndex = index;
                    });
                  },
                  itemCount: pages.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24 * scale),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Center(
                              child: Hero(
                                tag: 'onboarding_image_$index',
                                child: Image.asset(
                                  pages[index]['image']!,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 20 * scale),
                          if (pages[index]['note']!.isNotEmpty)
                            Row(
                              children: [
                                Container(
                                  width: 4 * scale,
                                  height: 20 * scale,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(2),
                                    color: noteColor,
                                  ),
                                ),
                                SizedBox(width: 10 * scale),
                                Expanded(
                                  child: Text(
                                    pages[index]['note']!,
                                    softWrap: true,
                                    style: TextStyle(
                                      fontSize: 15 * scale,
                                      fontWeight: FontWeight.bold,
                                      color: noteColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          SizedBox(height: 16 * scale),
                          Text(
                            pages[index]['title']!,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 28 * scale,
                              fontWeight: FontWeight.bold,
                              color: primaryText,
                              height: 1.3,
                            ),
                          ),
                          SizedBox(height: 12 * scale),
                          Text(
                            pages[index]['description']!,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 15 * scale,
                              color: secondaryText,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 16 * scale),
              if (currentIndex == 0)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24 * scale),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildFeatureCard(
                        icon: 'assets/images/onboarding/note_icon.png',
                        title: 'أوامر توريد آلية',
                        subtitle: 'مباشرة للمورد',
                        bg: cardBg,
                        primaryText: primaryText,
                        mutedText: mutedText,
                        brandBlue: brandBlue,
                        shadowColor: theme.shadowColor,
                        scale: scale,
                      ),
                      _buildFeatureCard(
                        icon: 'assets/images/onboarding/notification_icon.png',
                        title: 'تنبيه النواقص',
                        subtitle: 'قبل نفاد الكمية',
                        bg: cardBg,
                        primaryText: primaryText,
                        mutedText: mutedText,
                        brandBlue: brandBlue,
                        shadowColor: theme.shadowColor,
                        scale: scale,
                      ),
                    ],
                  ),
                ),
              SizedBox(height: 30 * scale),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(pages.length, (index) {
                  bool isSelected = currentIndex == index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: EdgeInsets.symmetric(horizontal: 4 * scale),
                    width: isSelected ? 28 * scale : 8 * scale,
                    height: 8 * scale,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4 * scale),
                      color: isSelected ? brandBlue : inactiveIndicator,
                    ),
                  );
                }),
              ),
              SizedBox(height: 40 * scale),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24 * scale),
                child: SizedBox(
                  width: width * 0.9,
                  height: 56 * scale,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandBlue,
                      foregroundColor: theme.colorScheme.onPrimary,
                      elevation: 4,
                      shadowColor: brandBlue.withValues(alpha: 0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16 * scale),
                      ),
                    ),
                    onPressed: () {
                      if (currentIndex == pages.length - 1) {
                        _completeOnboarding();
                      } else {
                        pageController.nextPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOutCubic,
                        );
                      }
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          currentIndex == pages.length - 1
                              ? 'ابدأ الآن'
                              : 'التالي',
                          style: TextStyle(
                            color: theme.colorScheme.onPrimary,
                            fontSize: 16 * scale,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (currentIndex != pages.length - 1) ...[
                          SizedBox(width: 8 * scale),
                          Icon(
                            Icons.arrow_back_rounded,
                            color: theme.colorScheme.onPrimary,
                            size: 20 * scale,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20 * scale),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required String icon,
    required String title,
    required String subtitle,
    required Color bg,
    required Color primaryText,
    required Color mutedText,
    required Color brandBlue,
    required Color shadowColor,
    required double scale,
  }) {
    return Container(
      width: 160 * scale,
      padding: EdgeInsets.all(12 * scale),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16 * scale),
        color: bg,
        boxShadow: [
          BoxShadow(
            color: shadowColor.withValues(alpha: 0.04),
            blurRadius: 10 * scale,
            offset: Offset(0, 4 * scale),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(8 * scale),
            decoration: BoxDecoration(
              color: brandBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10 * scale),
            ),
            child: Image.asset(icon, width: 24 * scale, height: 24 * scale),
          ),
          SizedBox(width: 10 * scale),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12 * scale,
                    fontWeight: FontWeight.bold,
                    color: primaryText,
                  ),
                ),
                SizedBox(height: 4 * scale),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11 * scale,
                    fontWeight: FontWeight.w400,
                    color: mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

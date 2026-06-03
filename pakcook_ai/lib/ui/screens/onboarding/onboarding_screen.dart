import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/constants/app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // State for Step 1
  String _selectedSpice = 'Medium';

  // State for Step 2
  bool _isVeg = false;
  bool _noBeef = false;
  bool _noSeafood = false;
  bool _dairyFree = false;

  // State for Step 3
  final Set<String> _selectedCuisines = {};
  final List<String> _allCuisines = [
    'Punjabi', 'Sindhi', 'KPK/Pashtun', 'Balochi',
    'Hyderabadi', 'Lahori', 'Karachi Style', 'All'
  ];

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _finishOnboarding() async {
    // Save preferences to local storage
    final box = Hive.box('settings');
    await box.put('onboarding_done', true);
    await box.put('pref_spice', _selectedSpice);
    await box.put('pref_veg', _isVeg);
    await box.put('pref_no_beef', _noBeef);
    await box.put('pref_no_seafood', _noSeafood);
    await box.put('pref_dairy_free', _dairyFree);
    await box.put('pref_cuisines', _selectedCuisines.toList());

    if (mounted) {
      context.go('/home');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mintBg,
      body: SafeArea(
        child: Column(
          children: [
            // Step Indicator
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  final isActive = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: isActive ? 10 : 6,
                    width: isActive ? 10 : 6,
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.primaryGreen : Colors.grey.shade400,
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),
            ),
            
            // Page View
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                children: [
                  _buildStep1(),
                  _buildStep2(),
                  _buildStep3(),
                ],
              ),
            ),

            // Bottom Navigation Actions
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Previous button
                  if (_currentPage > 0)
                    TextButton(
                      onPressed: _prevPage,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryGreen,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      child: const Text('← Pichla', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    )
                  else
                    const SizedBox(width: 80), // placeholder to keep next button right-aligned
                  
                  // Next / Finish button
                  if (_currentPage < 2)
                    ElevatedButton(
                      onPressed: _nextPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Agla →', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    )
                  else
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 16.0),
                        child: ElevatedButton(
                          onPressed: _nextPage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Shuru karein! 🍛', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppColors.saffronGold, AppColors.chiliRed],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Center(
              child: Icon(Icons.local_fire_department, size: 80, color: Colors.white),
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Kitna tez pasand hai?',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Aapki dish ki spice level chunein',
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.5,
            children: [
              _buildSpiceOption('Halka', 'Mild', '🌿'),
              _buildSpiceOption('Darmiyana', 'Medium', '🌶'),
              _buildSpiceOption('Tez', 'Spicy', '🌶🌶'),
              _buildSpiceOption('Bohot Tez', 'Very Spicy', '🌶🌶🌶'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpiceOption(String title, String engTitle, String icon) {
    final isSelected = _selectedSpice == engTitle;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedSpice = engTitle);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.mintBg : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primaryGreen : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: AppColors.primaryGreen.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ] : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 4),
            Text(title, style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: AppColors.textPrimary,
            )),
            Text(engTitle, style: const TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildStep2() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          const SizedBox(height: 24),
          const Text(
            'Koi parhezi hai?',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Ek ya zyada chunein',
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          
          _buildDietToggle(
            title: 'Halal Only',
            icon: Icons.mosque,
            value: true,
            onChanged: null, // Disabled toggle
          ),
          _buildDietToggle(
            title: 'Vegetarian',
            icon: Icons.eco,
            value: _isVeg,
            onChanged: (val) => setState(() => _isVeg = val),
          ),
          _buildDietToggle(
            title: 'No Beef',
            icon: Icons.set_meal, // Closer to meat
            value: _noBeef,
            onChanged: (val) => setState(() => _noBeef = val),
          ),
          _buildDietToggle(
            title: 'No Seafood',
            icon: Icons.phishing,
            value: _noSeafood,
            onChanged: (val) => setState(() => _noSeafood = val),
          ),
          _buildDietToggle(
            title: 'Dairy Free',
            icon: Icons.water_drop,
            value: _dairyFree,
            onChanged: (val) => setState(() => _dairyFree = val),
          ),
        ],
      ),
    );
  }

  Widget _buildDietToggle({
    required String title,
    required IconData icon,
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primaryGreen,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        secondary: Icon(icon, color: onChanged == null ? AppColors.textMuted : AppColors.primaryGreen),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _buildStep3() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          const SizedBox(height: 24),
          const Text(
            'Kaunsi cuisine pasand hai?',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Multi-select kar saktay hain',
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          
          Wrap(
            spacing: 12,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: _allCuisines.map((cuisine) {
              final isSelected = _selectedCuisines.contains(cuisine);
              return FilterChip(
                label: Text(cuisine),
                selected: isSelected,
                onSelected: (bool selected) {
                  setState(() {
                    if (cuisine == 'All') {
                      if (selected) {
                        _selectedCuisines.addAll(_allCuisines);
                      } else {
                        _selectedCuisines.clear();
                      }
                    } else {
                      if (selected) {
                        _selectedCuisines.add(cuisine);
                      } else {
                        _selectedCuisines.remove(cuisine);
                        _selectedCuisines.remove('All'); // remove all if one is unselected
                      }
                    }
                  });
                },
                backgroundColor: Colors.white,
                selectedColor: AppColors.primaryGreen,
                checkmarkColor: Colors.white,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: isSelected ? AppColors.primaryGreen : Colors.grey.shade300,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

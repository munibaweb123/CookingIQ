import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';
import '../../../core/constants/app_colors.dart';
import '../../../providers/pantry_provider.dart';
import '../../../data/models/pantry_item.dart';
import '../../widgets/ingredient_chip.dart';

enum InputMode { text, voice, photo }

class PantryInputScreen extends ConsumerStatefulWidget {
  const PantryInputScreen({super.key});

  @override
  ConsumerState<PantryInputScreen> createState() => _PantryInputScreenState();
}

class _PantryInputScreenState extends ConsumerState<PantryInputScreen> with SingleTickerProviderStateMixin {
  InputMode _currentMode = InputMode.text;
  final TextEditingController _textController = TextEditingController();
  
  // Voice simulation state
  bool _isListening = false;
  String _transcript = '';
  Timer? _mockVoiceTimer;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _textController.dispose();
    _mockVoiceTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _addIngredient(String name) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) return;

    final items = cleanName.split(',');
    for (var item in items) {
      final trimmedItem = item.trim();
      if (trimmedItem.isEmpty) continue;
      
      String category = 'other';
      final lowerName = trimmedItem.toLowerCase();
      if (['chicken', 'mutton', 'beef', 'fish', 'meat'].contains(lowerName)) {
        category = 'protein';
      } else if (['tamatar', 'piyaz', 'dhania', 'aloo', 'adrak', 'lehsan', 'onion', 'tomato'].contains(lowerName)) {
        category = 'vegetable';
      } else if (['haldi', 'namak', 'mirch', 'zeera', 'masala', 'salt'].contains(lowerName)) {
        category = 'spice';
      } else if (['dahi', 'milk', 'yogurt', 'cheese'].contains(lowerName)) {
        category = 'dairy';
      }

      ref.read(pantryProvider.notifier).addIngredient(PantryItem(
            name: trimmedItem,
            category: category,
          ));
    }
  }

  IngredientCategory _mapCategory(String category) {
    switch (category) {
      case 'protein': return IngredientCategory.protein;
      case 'vegetable': return IngredientCategory.vegetable;
      case 'spice': return IngredientCategory.spice;
      case 'dairy': return IngredientCategory.dairy;
      default: return IngredientCategory.other;
    }
  }

  void _toggleListening() {
    setState(() {
      _isListening = !_isListening;
      if (_isListening) {
        _transcript = 'Sun raha hoon...';
        // Simulate speech recognition
        _mockVoiceTimer = Timer(const Duration(seconds: 3), () {
          setState(() {
            _transcript = 'Tamatar, piyaz, chicken';
            _isListening = false;
            _addIngredient('Tamatar, piyaz, chicken');
          });
        });
      } else {
        _mockVoiceTimer?.cancel();
        _transcript = '';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final pantryItems = ref.watch(pantryProvider);
    final count = pantryItems.length;

    return Scaffold(
      backgroundColor: AppColors.mintBg,
      appBar: AppBar(
        title: const Text('Apni kitchen batayein 🧑🍳', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryGreen),
          onPressed: () => context.go('/home'),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(left: 20, right: 20, top: 16, bottom: 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInputMethodRow(),
                const SizedBox(height: 24),
                
                // Dynamic Input Area
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _currentMode == InputMode.text
                      ? _buildTextMode()
                      : _currentMode == InputMode.voice
                          ? _buildVoiceMode()
                          : _buildPhotoMode(),
                ),
                
                const SizedBox(height: 32),
                
                // Detected Ingredients
                if (count > 0) ...[
                  Row(
                    children: [
                      const Text(
                        'Mili hui cheezein:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const Spacer(),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (Widget child, Animation<double> animation) {
                          return ScaleTransition(scale: animation, child: child);
                        },
                        child: Text(
                          '$count ingredients detect huay',
                          key: ValueKey<int>(count),
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryGreen),
                        ),
                      ),
                    ],
                  ),
                  if (count < 4)
                    const Padding(
                      padding: EdgeInsets.only(top: 4.0, bottom: 12.0),
                      child: Text(
                        '2 aur darayein better results ke liye',
                        style: TextStyle(fontSize: 12, color: AppColors.saffronGold, fontStyle: FontStyle.italic),
                      ),
                    )
                  else
                    const SizedBox(height: 16),
                    
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...pantryItems.map((item) => IngredientChip(
                        label: item.name,
                        category: _mapCategory(item.category),
                        onDelete: () => ref.read(pantryProvider.notifier).removeIngredient(item),
                      )),
                      // Add manual chip
                      GestureDetector(
                        onTap: () => setState(() => _currentMode = InputMode.text),
                        child: Container(
                          height: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.3)),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add, size: 16, color: AppColors.textMuted),
                              SizedBox(width: 4),
                              Text('+ Aur darayein', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          
          // Sticky Bottom CTA
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: _buildBottomCTA(count),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomCTA(int count) {
    if (count == 0) {
      return ElevatedButton(
        onPressed: null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey.shade300,
          foregroundColor: Colors.grey.shade600,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text('Pehle ingredients darayein', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      );
    } else if (count < 3) {
      return ElevatedButton(
        onPressed: () => context.go('/cook/results'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.saffronGold,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text('⚠️ AI se poocho (kam ingredients)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      );
    } else {
      return ElevatedButton(
        onPressed: () => context.go('/cook/results'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Text('🤖 AI se poocho — $count ingredients', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      );
    }
  }

  Widget _buildInputMethodRow() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          _buildMethodToggle(InputMode.text, '✏️ Type'),
          _buildMethodToggle(InputMode.voice, '🎤 Voice'),
          _buildMethodToggle(InputMode.photo, '📷 Photo'),
        ],
      ),
    );
  }

  Widget _buildMethodToggle(InputMode mode, String label) {
    final isSelected = _currentMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentMode = mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryGreen : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextMode() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _textController,
          minLines: 3,
          maxLines: 6,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: 'Tamatar, dahi, chicken, adrak...',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2),
            ),
            suffixIcon: IconButton(
              icon: const Icon(Icons.send, color: AppColors.primaryGreen),
              onPressed: () {
                _addIngredient(_textController.text);
                _textController.clear();
              },
            ),
          ),
          onSubmitted: (value) {
            _addIngredient(value);
            _textController.clear();
          },
        ),
        const SizedBox(height: 8),
        const Text(
          'Enter dabao ya comma use karein',
          style: TextStyle(fontSize: 11, color: AppColors.textMuted, fontStyle: FontStyle.italic),
        ),
      ],
    );
  }

  Widget _buildVoiceMode() {
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: _toggleListening,
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: _isListening
                        ? Border.all(color: AppColors.primaryGreen.withValues(alpha: _pulseController.value), width: 4 + (_pulseController.value * 8))
                        : Border.all(color: Colors.grey.shade400, width: 2, style: BorderStyle.solid), // dashed border not native
                  ),
                  child: Icon(
                    Icons.mic,
                    size: 40,
                    color: _isListening ? AppColors.primaryGreen : Colors.grey.shade400,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _isListening ? 'Sun raha hoon...' : 'Bol ke batayein...',
            style: TextStyle(fontSize: 16, color: _isListening ? AppColors.primaryGreen : AppColors.textMuted),
          ),
          if (_transcript.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(_transcript, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
            ),
          ],
          if (_isListening) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: _toggleListening,
              child: const Text('Sunna band karo', style: TextStyle(color: AppColors.chiliRed)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPhotoMode() {
    return Center(
      child: Column(
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300, width: 2),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.camera_alt, size: 48, color: Colors.grey),
                SizedBox(height: 16),
                Text('Photo lein ya gallery se chunein', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  // Mock camera
                  _addIngredient('Piyaz, Adrak');
                },
                icon: const Icon(Icons.camera_alt, color: AppColors.primaryGreen),
                label: const Text('Camera', style: TextStyle(color: AppColors.primaryGreen)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primaryGreen),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(width: 16),
              OutlinedButton.icon(
                onPressed: () {
                  // Mock gallery
                  _addIngredient('Chicken, Dahi');
                },
                icon: const Icon(Icons.photo, color: AppColors.primaryGreen),
                label: const Text('Gallery', style: TextStyle(color: AppColors.primaryGreen)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primaryGreen),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

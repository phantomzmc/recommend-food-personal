import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user.dart';
import '../bloc/user/user_bloc.dart';
import '../bloc/user/user_event.dart';
import '../bloc/user/user_state.dart';

class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  String _selectedGender = 'Male';
  String _selectedActivityLevel = 'Moderate';
  List<String> _selectedDietaryPreferences = [];
  List<String> _selectedAllergies = [];
  List<String> _selectedCulturalPreferences = [];
  List<String> _selectedHealthGoals = [];

  final List<String> _genderOptions = ['Male', 'Female', 'Other'];
  final List<String> _activityLevels = [
    'Sedentary',
    'Light',
    'Moderate',
    'Active',
    'Very Active'
  ];
  final List<String> _dietaryOptions = [
    'Vegetarian',
    'Vegan',
    'Keto',
    'Paleo',
    'Mediterranean',
    'Low Carb',
    'Gluten Free'
  ];
  final List<String> _allergyOptions = [
    'Nuts',
    'Dairy',
    'Eggs',
    'Soy',
    'Shellfish',
    'Fish',
    'Wheat',
    'Sesame'
  ];
  final List<String> _culturalOptions = [
    'Asian',
    'Mediterranean',
    'Mexican',
    'Indian',
    'Italian',
    'American',
    'Middle Eastern'
  ];
  final List<String> _healthGoalOptions = [
    'Weight Loss',
    'Weight Gain',
    'Muscle Building',
    'Heart Health',
    'Diabetes Management',
    'General Wellness'
  ];

  @override
  void dispose() {
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Setup'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BlocListener<UserBloc, UserState>(
        listener: (context, state) {
          if (state is UserProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is UserProfileLoaded) {
            Navigator.of(context).pushReplacementNamed('/home');
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Tell us about yourself',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'This helps us provide personalized food recommendations',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Basic Information
                _buildSectionTitle('Basic Information'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _ageController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Age',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Required';
                          }
                          final age = int.tryParse(value);
                          if (age == null || age < 13 || age > 120) {
                            return 'Invalid age';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedGender,
                        decoration: const InputDecoration(
                          labelText: 'Gender',
                          border: OutlineInputBorder(),
                        ),
                        items: _genderOptions.map((gender) {
                          return DropdownMenuItem(
                            value: gender,
                            child: Text(gender),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedGender = value!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _heightController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Height (cm)',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Required';
                          }
                          final height = double.tryParse(value);
                          if (height == null || height < 100 || height > 250) {
                            return 'Invalid height';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _weightController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Weight (kg)',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Required';
                          }
                          final weight = double.tryParse(value);
                          if (weight == null || weight < 30 || weight > 300) {
                            return 'Invalid weight';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedActivityLevel,
                  decoration: const InputDecoration(
                    labelText: 'Activity Level',
                    border: OutlineInputBorder(),
                  ),
                  items: _activityLevels.map((level) {
                    return DropdownMenuItem(
                      value: level,
                      child: Text(level),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedActivityLevel = value!;
                    });
                  },
                ),

                const SizedBox(height: 32),

                // Dietary Preferences
                _buildSectionTitle('Dietary Preferences'),
                const SizedBox(height: 16),
                _buildMultiSelectChips(
                  options: _dietaryOptions,
                  selectedOptions: _selectedDietaryPreferences,
                  onSelectionChanged: (selected) {
                    setState(() {
                      _selectedDietaryPreferences = selected;
                    });
                  },
                ),

                const SizedBox(height: 32),

                // Allergies
                _buildSectionTitle('Allergies & Intolerances'),
                const SizedBox(height: 16),
                _buildMultiSelectChips(
                  options: _allergyOptions,
                  selectedOptions: _selectedAllergies,
                  onSelectionChanged: (selected) {
                    setState(() {
                      _selectedAllergies = selected;
                    });
                  },
                ),

                const SizedBox(height: 32),

                // Cultural Preferences
                _buildSectionTitle('Cultural Food Preferences'),
                const SizedBox(height: 16),
                _buildMultiSelectChips(
                  options: _culturalOptions,
                  selectedOptions: _selectedCulturalPreferences,
                  onSelectionChanged: (selected) {
                    setState(() {
                      _selectedCulturalPreferences = selected;
                    });
                  },
                ),

                const SizedBox(height: 32),

                // Health Goals
                _buildSectionTitle('Health Goals'),
                const SizedBox(height: 16),
                _buildMultiSelectChips(
                  options: _healthGoalOptions,
                  selectedOptions: _selectedHealthGoals,
                  onSelectionChanged: (selected) {
                    setState(() {
                      _selectedHealthGoals = selected;
                    });
                  },
                ),

                const SizedBox(height: 48),

                BlocBuilder<UserBloc, UserState>(
                  builder: (context, state) {
                    return ElevatedButton(
                      onPressed: state is UserLoading
                          ? null
                          : () {
                              if (_formKey.currentState!.validate()) {
                                _createProfile(context);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: state is UserLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'Complete Setup',
                              style: TextStyle(fontSize: 16),
                            ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildMultiSelectChips({
    required List<String> options,
    required List<String> selectedOptions,
    required Function(List<String>) onSelectionChanged,
  }) {
    return Wrap(
      spacing: 8.0,
      runSpacing: 4.0,
      children: options.map((option) {
        final isSelected = selectedOptions.contains(option);
        return FilterChip(
          label: Text(option),
          selected: isSelected,
          onSelected: (selected) {
            final newSelection = List<String>.from(selectedOptions);
            if (selected) {
              newSelection.add(option);
            } else {
              newSelection.remove(option);
            }
            onSelectionChanged(newSelection);
          },
          selectedColor: Colors.green.withValues(alpha: 0.3),
          checkmarkColor: Colors.green,
        );
      }).toList(),
    );
  }

  void _createProfile(BuildContext context) async {
    // Get current user ID from the bloc state
    final userBloc = context.read<UserBloc>();
    final currentState = userBloc.state;

    if (currentState is UserAuthenticated) {
      final profile = UserProfile(
        userId: currentState.user.id,
        age: int.parse(_ageController.text),
        gender: _selectedGender,
        height: double.parse(_heightController.text),
        weight: double.parse(_weightController.text),
        activityLevel: _selectedActivityLevel,
        dietaryPreferences: _selectedDietaryPreferences,
        allergies: _selectedAllergies,
        culturalPreferences: _selectedCulturalPreferences,
        healthGoals: _selectedHealthGoals,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      userBloc.add(CreateUserProfile(profile));
    }
  }
}

import 'dart:io';
import 'package:flutter/foundation.dart'; // Add this import
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import 'package:seva_spends/providers/auth_provider.dart';
import 'package:seva_spends/providers/expense_provider.dart';
import 'package:seva_spends/data/models/expense_model.dart';

class AddExpensePage extends StatefulWidget {
  const AddExpensePage({super.key});

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  String _selectedCategory = 'Grocery';
  String _selectedType = 'expense';
  String _selectedMode = 'cash';
  List<String> _selectedTags = [];
  DateTime _selectedDate = DateTime.now();
  
  bool _hasBill = false;
  String? _billImagePath;
  String? _billImageUrl;
  bool _isUploadingBill = false;
  String _isReimbursable = 'no'; // Add this line
  
  final List<String> _categories = [
    'Grocery',
    'Vegetables',
    'Dairy',
    'Maintenance',
    'Bills',
    'Medicines',
    'Tickets',
    'Yatra',
    'Deity',
    'Other'
  ];

  final List<String> _types = [
    'expense',
    'income',
    'refund',
    'transfer'
  ];

  final List<String> _modes = [
    'cash',
    'card',
    'online',
    'upi',
    'bank_transfer',
    'cheque'
  ];
  
  final List<String> _availableTags = [
    'Reguler',
    'Miscellaneous',
    'Milk',
    'Curd',
    'Paneer',
    'Yatra',
    'Electricity',
    'Gas',
    'Water',
    'Internet'
  ];

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final smallScreen = screenSize.width < 360;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Add Expense',
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: const Color(0xFF2C3E50),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.save_rounded),
            onPressed: _saveExpense,
          ),
        ],
      ),
      body: Consumer2<AuthProvider, ExpenseProvider>(
        builder: (context, authProvider, expenseProvider, child) {
          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: smallScreen ? 16 : 20,
                vertical: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title Field
                  _buildFormLabel('Title'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _titleController,
                    hintText: 'Enter expense title',
                    icon: Icons.title,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter expense title';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // Type Dropdown
                  _buildFormLabel('Type'),
                  const SizedBox(height: 8),
                  _buildDropdown(
                    value: _selectedType,
                    items: _types,
                    icon: Icons.category,
                    onChanged: (value) {
                      setState(() {
                        _selectedType = value!;
                      });
                    },
                    itemBuilder: (type) {
                      return Row(
                        children: [
                          Icon(
                            _getTypeIcon(type),
                            size: 18,
                            color: _getTypeColor(type),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _capitalizeFirst(type),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  
                  // Amount Field
                  _buildFormLabel('Amount'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _amountController,
                    hintText: 'Enter amount',
                    icon: Icons.currency_rupee_rounded,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    prefixText: 'Rs.',
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter amount';
                      }
                      final amount = double.tryParse(value);
                      if (amount == null || amount <= 0) {
                        return 'Please enter valid amount';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // Mode Dropdown
                  _buildFormLabel('Payment Mode'),
                  const SizedBox(height: 8),
                  _buildDropdown(
                    value: _selectedMode,
                    items: _modes,
                    icon: Icons.payment_rounded,
                    onChanged: (value) {
                      setState(() {
                        _selectedMode = value!;
                      });
                    },
                    itemBuilder: (mode) {
                      return Row(
                        children: [
                          Icon(
                            _getModeIcon(mode),
                            size: 18,
                            color: const Color(0xFF3498DB),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            _formatModeText(mode),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  
                  // Category Dropdown
                  _buildFormLabel('Category'),
                  const SizedBox(height: 8),
                  _buildDropdown(
                    value: _selectedCategory,
                    items: _categories,
                    icon: Icons.category_rounded,
                    onChanged: (value) {
                      setState(() {
                        _selectedCategory = value!;
                      });
                    },
                    itemBuilder: (category) {
                      return Text(
                        category,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Date Picker
                  _buildFormLabel('Date'),
                  const SizedBox(height: 8),
                  _buildDatePicker(),
                  const SizedBox(height: 20),
                  
                  // Tags Section
                  _buildFormLabel('Tags'),
                  const SizedBox(height: 12),
                  _buildTagsSelector(),
                  const SizedBox(height: 20),
                  
                  // Description Field
                  _buildFormLabel('Description'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _descriptionController,
                    hintText: 'Enter description (optional)',
                    icon: Icons.description_rounded,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),

                  // Is Reimbursable Dropdown
                  _buildFormLabel('Is Reimbursable'),
                  const SizedBox(height: 8),
                  _buildDropdown(
                    value: _isReimbursable,
                    items: ['yes', 'no'],
                    icon: Icons.assignment_return,
                    onChanged: (value) {
                      setState(() {
                        _isReimbursable = value!;
                      });
                    },
                    itemBuilder: (option) {
                      return Text(
                        option[0].toUpperCase() + option.substring(1),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // Have Bill Checkbox Section
                  _buildBillUploadSection(),
                  const SizedBox(height: 30),
                  
                  // Save Button
                  _buildSaveButton(expenseProvider),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFormLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        '$label *',
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Color(0xFF2C3E50),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    String? prefixText,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: const TextStyle(
          color: Color(0xFF2C3E50),
          fontSize: 16,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            color: const Color(0xFF95A5A6),
            fontSize: 15,
          ),
          prefixIcon: Icon(icon, color: const Color(0xFF3498DB)),
          prefixText: prefixText,
          prefixStyle: const TextStyle(
            color: Color(0xFF2C3E50),
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF3498DB), width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red, width: 1.5),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
        validator: validator,
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T value,
    required List<T> items,
    required IconData icon,
    required void Function(T?) onChanged,
    required Widget Function(T) itemBuilder,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonFormField<T>(
        value: value,
        isExpanded: true,
        icon: const Icon(Icons.arrow_drop_down_rounded, color: Color(0xFF3498DB)),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color(0xFF3498DB)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF3498DB), width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
        items: items.map((item) {
          return DropdownMenuItem(
            value: item,
            child: itemBuilder(item),
          );
        }).toList(),
        onChanged: onChanged,
        dropdownColor: Colors.white,
      )
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: _selectDate,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_rounded, color: Color(0xFF3498DB)),
            const SizedBox(width: 16),
            Text(
              '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF2C3E50),
              ),
            ),
            const Spacer(),
            const Icon(Icons.arrow_drop_down_rounded, color: Color(0xFF3498DB)),
          ],
        ),
      ),
    );
  }

  Widget _buildTagsSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Wrap(
        spacing: 8.0,
        runSpacing: 8.0,
        children: _availableTags.map((tag) {
          final isSelected = _selectedTags.contains(tag);
          return FilterChip(
            label: Text(tag),
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFF2C3E50),
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              fontSize: 14,
            ),
            selected: isSelected,
            backgroundColor: Colors.grey[200],
            selectedColor: const Color(0xFF3498DB),
            checkmarkColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            onSelected: (selected) {
              setState(() {
                if (selected) {
                  _selectedTags.add(tag);
                } else {
                  _selectedTags.remove(tag);
                }
              });
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBillUploadSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Transform.scale(
                scale: 1.1,
                child: Checkbox(
                  value: _hasBill,
                  activeColor: const Color(0xFF3498DB),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  onChanged: (bool? value) {
                    setState(() {
                      _hasBill = value ?? false;
                      if (!_hasBill) {
                        _billImagePath = null;
                        _billImageUrl = null;
                      }
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'I have a bill/receipt for this expense',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF2C3E50),
                ),
              ),
            ],
          ),
          
          if (_hasBill) ...[
            const SizedBox(height: 16),
            const Divider(height: 1, thickness: 1, color: Color(0xFFECF0F1)),
            const SizedBox(height: 16),
            
            if (_billImagePath != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Color(0xFF2ECC71), size: 20),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Bill image selected',
                        style: TextStyle(
                          color: Color(0xFF2C3E50),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _billImagePath = null;
                          _billImageUrl = null;
                        });
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFE74C3C),
                        padding: EdgeInsets.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text('Remove'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isUploadingBill ? null : () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_rounded, size: 18),
                    label: const Text('Take Photo'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3498DB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isUploadingBill ? null : () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_rounded, size: 18),
                    label: const Text('Gallery'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF3498DB),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: Color(0xFF3498DB)),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
            
            if (_isUploadingBill) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: const Color(0xFF3498DB),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Uploading bill...',
                    style: TextStyle(
                      color: Color(0xFF2C3E50),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSaveButton(ExpenseProvider expenseProvider) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: (expenseProvider.isLoading || _isUploadingBill) ? null : _saveExpense,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3498DB),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: expenseProvider.isLoading
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Saving...',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
            : _isUploadingBill
                ? const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Uploading Bill...',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                : const Text(
                    'Save Expense',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
      ),
    );
  }

  // Existing helper methods
  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'expense':
        return Icons.remove_circle_outline;
      case 'income':
        return Icons.add_circle_outline;
      case 'refund':
        return Icons.undo;
      case 'transfer':
        return Icons.swap_horiz;
      default:
        return Icons.help_outline;
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'expense':
        return Colors.red;
      case 'income':
        return Colors.green;
      case 'refund':
        return Colors.blue;
      case 'transfer':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getModeIcon(String mode) {
    switch (mode) {
      case 'cash':
        return Icons.money;
      case 'card':
        return Icons.credit_card;
      case 'online':
        return Icons.computer;
      case 'upi':
        return Icons.qr_code;
      case 'bank_transfer':
        return Icons.account_balance;
      case 'cheque':
        return Icons.receipt;
      default:
        return Icons.payment;
    }
  }

  String _formatModeText(String mode) {
    switch (mode) {
      case 'bank_transfer':
        return 'Bank Transfer';
      case 'upi':
        return 'UPI';
      default:
        return _capitalizeFirst(mode);
    }
  }

  String _capitalizeFirst(String text) {
    return text.isNotEmpty ? text[0].toUpperCase() + text.substring(1) : text;
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF3498DB),
              onPrimary: Colors.white,
              onSurface: Color(0xFF2C3E50),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF3498DB),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // Existing image upload methods
  Future<void> _pickImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _billImagePath = image.path;
          _isUploadingBill = true;
        });

        // For web, we need to handle XFile differently
        if (kIsWeb) {
          // Create a temporary file-like object for web
          final bytes = await image.readAsBytes();
          await _uploadToCloudinaryWeb(bytes, image.name);
        } else {
          // For mobile, use the existing method
          await _uploadToCloudinary(File(image.path));
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _uploadToCloudinary(File imageFile) async {
    try {
      const String cloudName = 'dpb06f1id';
      const String uploadPreset = 'SevaSpends';
      
      final uri = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
      
      final request = http.MultipartRequest('POST', uri);
      request.fields['upload_preset'] = uploadPreset;
      request.fields['folder'] = 'expense_bills';
      
      // Platform-specific file handling
      if (kIsWeb) {
        // For web platform - use bytes
        final bytes = await imageFile.readAsBytes();
        request.files.add(http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: 'expense_bill.jpg',
        ));
      } else {
        // For mobile platforms - use file path
        request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));
      }
      
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(responseBody);
        setState(() {
          _billImageUrl = data['secure_url'];
          _isUploadingBill = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bill uploaded successfully!'),
            backgroundColor: Color(0xFF2ECC71),
          ),
        );
      } else {
        throw Exception('Upload failed: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _isUploadingBill = false;
        _billImagePath = null;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Upload failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _uploadToCloudinaryWeb(Uint8List bytes, String fileName) async {
    try {
      const String cloudName = 'dpb06f1id';
      const String uploadPreset = 'SevaSpends';
      
      final uri = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
      
      final request = http.MultipartRequest('POST', uri);
      request.fields['upload_preset'] = uploadPreset;
      request.fields['folder'] = 'expense_bills';
      
      request.files.add(http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: fileName,
      ));
      
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(responseBody);
        setState(() {
          _billImageUrl = data['secure_url'];
          _isUploadingBill = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bill uploaded successfully!'),
            backgroundColor: Color(0xFF2ECC71),
          ),
        );
      } else {
        throw Exception('Upload failed: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _isUploadingBill = false;
        _billImagePath = null;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Upload failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _saveExpense() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_hasBill && _billImageUrl == null && !_isUploadingBill) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload the bill or uncheck "Have Bill" option'),
          backgroundColor: Color(0xFFF39C12),
        ),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final expenseProvider = Provider.of<ExpenseProvider>(context, listen: false);
    
    if (authProvider.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User not authenticated'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Get project ID from user profile
    final userProfile = authProvider.userProfile;
    final projectId = userProfile?['projectId'] as String?;

    // Check if project ID is empty or null
    if (projectId == null || projectId.trim().isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text(
            'Project Not Assigned',
            style: TextStyle(
              color: Color(0xFF2C3E50),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'You need to be assigned to a project before you can add expenses. '
            'Please contact your administrator to assign you to a project.',
            style: TextStyle(color: Color(0xFF7F8C8D)),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(
                'OK',
                style: TextStyle(
                  color: Color(0xFF3498DB),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
      return;
    }

    final expense = ExpenseModel(
      id: '',
      title: _titleController.text.trim(),
      type: _selectedType,
      amount: double.parse(_amountController.text),
      mode: _selectedMode,
      category: _selectedCategory,
      tags: _selectedTags,
      date: _selectedDate,
      userId: authProvider.user!.uid,
      projectId: projectId,
      description: _descriptionController.text.trim().isEmpty 
          ? null 
          : _descriptionController.text.trim(),
      receiptUrl: _billImageUrl,
      isReimbursable: _isReimbursable, // Add this line
    );

    final success = await expenseProvider.addExpense(expense);
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Expense added successfully!'),
          backgroundColor: Color(0xFF2ECC71),
        ),
      );
      
      // Clear form after successful submission
      _titleController.clear();
      _amountController.clear();
      _descriptionController.clear();
      setState(() {
        _selectedCategory = 'Grocery';
        _selectedType = 'expense';
        _selectedMode = 'cash';
        _selectedTags = [];
        _selectedDate = DateTime.now();
        _hasBill = false;
        _billImagePath = null;
        _billImageUrl = null;
      });
      
      // Navigate back to home or dashboard instead of just popping
      Navigator.of(context).pushReplacementNamed('/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add expense: ${expenseProvider.errorMessage}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}
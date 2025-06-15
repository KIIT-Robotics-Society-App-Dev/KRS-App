import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'dart:convert';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: EditMoMPage(),
  ));
}

const Color bgColor = Color(0xFF06142E);
const Color orangeColor = Color(0xFFE5A122);

class EditMoMPage extends StatefulWidget {
  final String? initialTitle;
  final String? initialLink;
  final String? initialType;
  final List<String>? initialDomains;

  const EditMoMPage({
    super.key,
    this.initialTitle,
    this.initialLink,
    this.initialType,
    this.initialDomains,
  });

  @override
  State<EditMoMPage> createState() => _EditMoMPageState();
}

class _EditMoMPageState extends State<EditMoMPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController titleController;
  late TextEditingController linkController;
  String selectedType = 'Domain-Specific';
  List<String> domains = [
    'Operations', 'Marketing', 'Content', 'Video Editing',
    'Graphic Designing', 'Photography', 'App Development',
    'Web Development', 'ML', 'Embedded',
  ];
  List<String> selectedDomains = [];

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.initialTitle ?? '');
    linkController = TextEditingController(text: widget.initialLink ?? '');
    selectedType = widget.initialType ?? 'Domain-Specific';
    selectedDomains = widget.initialDomains ?? ['Operations', 'Marketing'];
  }

  @override
  void dispose() {
    titleController.dispose();
    linkController.dispose();
    super.dispose();
  }

  void _saveMoM() async {
    if (_formKey.currentState!.validate() && selectedDomains.isNotEmpty) {
      final url = Uri.parse(
        'https://krs-app-server.vercel.app/api/mom/edit/6842f90a06535315f15c74bb',
      );

      final body = {
        "title": titleController.text.trim(),
        "docLink": linkController.text.trim(),
        "domains": selectedDomains,
        "meetType": selectedType.toLowerCase().replaceAll(' ', '-'),
      };

      try {
        final response = await http.put(
          url,
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(body),
        );

        if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'MoM updated successfully!',
                style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500),
              ),
              backgroundColor: orangeColor,
            ),
          );
          Navigator.pop(context);
        } else {
          throw Exception('Failed to update: ${response.statusCode}');
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: ${e.toString()}',
              style: const TextStyle(fontFamily: 'Poppins'),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else if (selectedDomains.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select at least one domain.',
            style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w500),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: orangeColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                'Edit MoM',
                style: TextStyle(
                  fontSize: width * 0.08,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                  color: orangeColor,
                  shadows: const [Shadow(blurRadius: 10, color: orangeColor)],
                ),
              ),
              const SizedBox(height: 30),
              _buildLabel('MoM TITLE'),
              _buildTextField(titleController, 'Enter title...'),
              _buildLabel('MoM LINK'),
              _buildTextField(linkController, 'Enter link...'),
              _buildLabel('DOMAINS'),
              _buildDomainSelection(),
              _buildLabel('MoM TYPE'),
              _buildDropdown(),
              const SizedBox(height: 40),
              Center(
                child: ElevatedButton(
                  onPressed: _saveMoM,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orangeColor,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 5,
                  ),
                  child: const Text(
                    'Save',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            color: orangeColor,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            fontFamily: 'Poppins',
          ),
        ),
      );

  Widget _buildTextField(TextEditingController controller, String hint) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.white, fontFamily: 'Poppins'),
      decoration: _inputDecoration(hint),
      validator: (value) => value!.isEmpty ? 'Required field' : null,
    );
  }

  Widget _buildDomainSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < domains.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(child: _buildDomainCheckbox(domains[i])),
                if (i + 1 < domains.length)
                  Expanded(child: _buildDomainCheckbox(domains[i + 1]))
                else
                  const Expanded(child: SizedBox()),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildDomainCheckbox(String domain) {
    bool isSelected = selectedDomains.contains(domain);
    return InkWell(
      onTap: () {
        setState(() {
          if (isSelected) {
            selectedDomains.remove(domain);
          } else {
            selectedDomains.add(domain);
          }
        });
      },
      child: Row(
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: isSelected ? orangeColor : Colors.transparent,
              border: Border.all(color: orangeColor, width: 2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: isSelected
                ? const Icon(Icons.check, size: 12, color: Colors.black)
                : null,
          ),
          const SizedBox(width: 8),
          Text(
            domain,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown() {
    return DropdownButtonFormField<String>(
      dropdownColor: Colors.grey[900],
      value: selectedType,
      style: const TextStyle(color: Colors.white, fontFamily: 'Poppins'),
      decoration: _inputDecoration('Select Meeting Type'),
      icon: const Icon(Icons.keyboard_arrow_down, color: orangeColor),
      items: ['Leads Only', 'Domain-Specific', 'Inter-Domain']
          .map(
            (type) => DropdownMenuItem(
              value: type,
              child: Text(
                type,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          )
          .toList(),
      onChanged: (val) => setState(() => selectedType = val!),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey, fontFamily: 'Poppins'),
      filled: true,
      fillColor: Colors.grey[900],
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderSide: const BorderSide(color: orangeColor),
        borderRadius: BorderRadius.circular(8),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: orangeColor),
        borderRadius: BorderRadius.circular(8),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: orangeColor, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.red),
        borderRadius: BorderRadius.circular(8),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Colors.red, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}

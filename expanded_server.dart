import 'package:flutter/material.dart';

// ---- Modern color palette: white + light purple (matches DummyDashboard) ----
class _Palette {
  static const Color pageBg = Color(0xFFF8F6FD); // near-white lavender wash
  static const Color cardBg = Colors.white;
  static const Color primary = Color(0xFF7C5CFC); // vivid violet
  static const Color primaryDark = Color(0xFF5B3FE0); // deeper violet
  static const Color border = Color(0xFFE4DEFB); // pale purple border
  static const Color heading = Color(0xFF332B52); // deep plum for contrast text
  static const Color mutedText = Color(0xFFA79CC7);
}

class RackDetailPage extends StatefulWidget {
  final int slotPosition;
  final String currentName;
  final ValueChanged<String> onNameSaved;

  const RackDetailPage({
    super.key,
    required this.slotPosition,
    required this.currentName,
    required this.onNameSaved,
  });

  @override
  State<RackDetailPage> createState() => _RackDetailPageState();
}

class _RackDetailPageState extends State<RackDetailPage> {
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _Palette.pageBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: _Palette.primary.withOpacity(0.08),
        centerTitle: true,
        iconTheme: const IconThemeData(color: _Palette.primaryDark),
        title: Text(
          'Configure Slot Position ${widget.slotPosition}',
          style: const TextStyle(
            color: _Palette.heading,
            fontWeight: FontWeight.w700,
            fontSize: 18,
            letterSpacing: 0.2,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            padding: const EdgeInsets.all(32.0),
            constraints: const BoxConstraints(maxWidth: 500),
            decoration: BoxDecoration(
              color: _Palette.cardBg,
              border: Border.all(color: _Palette.border, width: 1.4),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: _Palette.primary.withOpacity(0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Small circular badge with the slot number, sitting above the title
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _Palette.primary.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${widget.slotPosition}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _Palette.primaryDark,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Slot ${widget.slotPosition}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _Palette.heading,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Assign or update the rack name for this slot',
                  style: TextStyle(
                    fontSize: 13,
                    color: _Palette.mutedText,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                TextField(
                  controller: _nameController,
                  style: const TextStyle(color: _Palette.heading),
                  decoration: InputDecoration(
                    labelText: 'Rack name',
                    labelStyle: TextStyle(color: _Palette.mutedText),
                    hintText: 'Enter rack name',
                    hintStyle: TextStyle(color: _Palette.mutedText.withOpacity(0.7)),
                    filled: true,
                    fillColor: _Palette.pageBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: _Palette.border, width: 1.2),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: _Palette.border, width: 1.2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: _Palette.primary, width: 1.6),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: () {
                    widget.onNameSaved(_nameController.text);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _Palette.primary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Save',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
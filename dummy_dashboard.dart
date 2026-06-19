import 'package:flutter/material.dart';
import 'package:registration_app/expanded_server.dart';

// ---- Modern color palette: white + light purple ----
class _Palette {
  static const Color pageBg = Color(0xFFF8F6FD); // near-white lavender wash
  static const Color cardBg = Colors.white;
  static const Color cardFilledBg = Color(0xFFF1ECFE); // soft lilac fill
  static const Color primary = Color(0xFF7C5CFC); // vivid violet
  static const Color primaryDark = Color(0xFF5B3FE0); // deeper violet (text/icons)
  static const Color borderEmpty = Color(0xFFE4DEFB); // pale purple border
  static const Color borderFilled = Color(0xFFC9BBFB); // stronger purple border
  static const Color hoverTint = Color(0xFFE9E1FE);
  static const Color mutedText = Color(0xFFA79CC7);
  static const Color heading = Color(0xFF332B52); // deep plum for contrast text
}

class DummyDashboard extends StatefulWidget {
  final String username;
  const DummyDashboard({super.key, required this.username});

  @override
  State<DummyDashboard> createState() => _DummyDashboardState();
}

class _DummyDashboardState extends State<DummyDashboard> {
  late Map<int, String> slotRackNames;

  @override
  void initState() {
    super.initState();
    slotRackNames = {};
    for (int i = 1; i <= 20; i++) {
      slotRackNames[i] = "";
    }
  }

  void _navigateToSetup(int slotNumber) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RackDetailPage(
          slotPosition: slotNumber,
          currentName: slotRackNames[slotNumber]!,
          onNameSaved: (newName) {
            setState(() {
              slotRackNames[slotNumber] = newName;
            });
          },
        ),
      ),
    );
  }

  Widget _buildRackPair(int leftId, int rightId) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildSingleRackSlot(leftId, isLeft: true),
        _buildSingleRackSlot(rightId, isLeft: false),
      ],
    );
  }

  Widget _buildSingleRackSlot(int id, {required bool isLeft}) {
    String assignedRackName = slotRackNames[id] ?? "";
    bool hasRack = assignedRackName.trim().isNotEmpty;

    // Base slot UI layout
    Widget slotContent(bool isDraggingVisual) {
      return Container(
        width: 130,
        height: 170,
        decoration: BoxDecoration(
          color: isDraggingVisual
              ? Colors.white.withOpacity(0.6)
              : (hasRack ? _Palette.cardFilledBg : _Palette.cardBg),
          borderRadius: BorderRadius.only(
            topLeft: isLeft ? const Radius.circular(18) : Radius.zero,
            bottomLeft: isLeft ? const Radius.circular(18) : Radius.zero,
            topRight: !isLeft ? const Radius.circular(18) : Radius.zero,
            bottomRight: !isLeft ? const Radius.circular(18) : Radius.zero,
          ),
          border: Border.all(
            color: hasRack ? _Palette.borderFilled : _Palette.borderEmpty,
            width: hasRack ? 1.4 : 1.2,
          ),
          boxShadow: isDraggingVisual
              ? []
              : [
                  BoxShadow(
                    color: _Palette.primary.withOpacity(hasRack ? 0.10 : 0.04),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: isDraggingVisual ? null : () => _navigateToSetup(id),
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Container(
                      alignment: Alignment.center,
                      child: hasRack
                          ? Text(
                              assignedRackName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: _Palette.primaryDark,
                                decoration: TextDecoration.none,
                                height: 1.3,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            )
                          : Icon(Icons.add_rounded,
                              color: _Palette.primary.withOpacity(0.45), size: 22),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: hasRack
                            ? _Palette.primary.withOpacity(0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$id',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                          color: hasRack ? _Palette.primaryDark : _Palette.mutedText,
                          decoration: TextDecoration.none,
                        ),
                        textAlign: TextAlign.center,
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

    // Wrap slot layout with Drag & Drop components
    return DragTarget<int>(
      onWillAcceptWithDetails: (details) {
        // Only accept the drop if the target slot is empty and it's not dropped onto itself
        return !hasRack && details.data != id;
      },
      onAcceptWithDetails: (details) {
        int sourceSlotId = details.data;
        setState(() {
          slotRackNames[id] = slotRackNames[sourceSlotId]!; // Move server layout to new slot
          slotRackNames[sourceSlotId] = "";                 // Clear out the older slot location
        });
      },
      builder: (context, candidateData, rejectedData) {
        bool isHovering = candidateData.isNotEmpty;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: isHovering ? _Palette.hoverTint : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: hasRack
              ? Draggable<int>(
                  data: id, // Pass the originating ID as the payload data
                  feedback: Material(
                    color: Colors.transparent,
                    child: Opacity(
                      opacity: 0.85,
                      child: slotContent(true),
                    ),
                  ),
                  childWhenDragging: Opacity(
                    opacity: 0.3,
                    child: slotContent(false),
                  ),
                  child: slotContent(false),
                )
              : slotContent(false),
        );
      },
    );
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
        title: const Text(
          'Data Server Management',
          style: TextStyle(
            color: _Palette.heading,
            fontWeight: FontWeight.w700,
            fontSize: 19,
            letterSpacing: 0.2,
          ),
        ),
        iconTheme: const IconThemeData(color: _Palette.primaryDark),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // TOP ROW: 11 to 20
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildRackPair(11, 12),
                  const SizedBox(width: 32),
                  _buildRackPair(13, 14),
                  const SizedBox(width: 32),
                  _buildRackPair(15, 16),
                  const SizedBox(width: 32),
                  _buildRackPair(17, 18),
                  const SizedBox(width: 32),
                  _buildRackPair(19, 20),
                ],
              ),
              const SizedBox(height: 64),

              // BOTTOM ROW: 1 to 10
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildRackPair(1, 2),
                  const SizedBox(width: 32),
                  _buildRackPair(3, 4),
                  const SizedBox(width: 32),
                  _buildRackPair(5, 6),
                  const SizedBox(width: 32),
                  _buildRackPair(7, 8),
                  const SizedBox(width: 32),
                  _buildRackPair(9, 10),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.transparent,
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 20.0, top: 4.0),
          child: Center(
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.logout_rounded, size: 18, color: Colors.white),
              label: const Text(
                'Log Out',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _Palette.primary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
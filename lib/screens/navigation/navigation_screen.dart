import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/navigation_controller.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/offline_banner.dart';
import '../../models/campus_location.dart';
import '../../services/location_resolver.dart';
import '../map/campus_map_screen.dart';

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key, this.initialDestinationId});

  final String? initialDestinationId;

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  String _selectedStartNode = 'N001';
  String? _selectedDestLocationId;

  @override
  void initState() {
    super.initState();
    final nav = context.read<NavigationController>();
    if (nav.startNode != null) {
      _selectedStartNode = nav.startNode!;
    }
    _selectedDestLocationId = widget.initialDestinationId ?? nav.selectedLocation?.id;

    if (_selectedDestLocationId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _applyRoute();
      });
    }
  }

  void _applyRoute() {
    final resolver = context.read<LocationResolver>();
    final nav = context.read<NavigationController>();

    final destLoc = resolver.allLocations.firstWhere(
      (l) => l.id == _selectedDestLocationId,
      orElse: () => resolver.allLocations.first,
    );

    nav.setStart(
      nodeId: _selectedStartNode,
      label: _getStartNodeLabel(_selectedStartNode),
    );

    nav.calculateRoute(
      startId: _selectedStartNode,
      startName: _getStartNodeLabel(_selectedStartNode),
      destinationId: destLoc.nodeId,
      destinationName: destLoc.name,
    );
  }

  String _getStartNodeLabel(String nodeId) {
    switch (nodeId) {
      case 'N001':
        return 'Main Campus Entrance Gate';
      case 'N002':
        return 'Central Plaza Crossroads';
      case 'N003':
        return 'Building A Main Entrance';
      case 'N010':
        return 'Building A (Floor 1 Stairs)';
      case 'N030':
        return 'Library Entrance (Building B)';
      default:
        return 'Current Position';
    }
  }

  void _open3DNavigation() {
    final nav = context.read<NavigationController>();
    if (nav.currentRoute == null) {
      showAppSnackBar(context, 'Please select a destination first.', isError: true);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CampusMapScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolver = context.watch<LocationResolver>();
    final nav = context.watch<NavigationController>();
    //final locations = resolver.allLocations;
    final locations = resolver.allLocations
        .where((loc) => loc.id.trim().isNotEmpty)
        .toList();

    final uniqueLocations = <String, CampusLocation>{};
    for (final loc in locations) {
      uniqueLocations.putIfAbsent(loc.id, () => loc);
    }

    final dropdownLocations = uniqueLocations.values.toList();

    final selectedDestinationExists =
        _selectedDestLocationId != null &&
            dropdownLocations.any((loc) => loc.id == _selectedDestLocationId);

    final safeSelectedDestinationId =
    selectedDestinationExists ? _selectedDestLocationId : null;

    final route = nav.currentRoute;

    CampusLocation? selectedLoc;
    if (_selectedDestLocationId != null) {
      for (final loc in locations) {
        if (loc.id == _selectedDestLocationId) {
          selectedLoc = loc;
          break;
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Navigate'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Origin & Destination Card
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // FROM
                        const Text(
                          'FROM',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.blueGrey,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: _selectedStartNode,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(
                              Icons.my_location,
                              color: Color(0xFF1E88E5), // Blue avatar origin
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'N001',
                              child: Text(_getStartNodeLabel('N001')),
                            ),
                            DropdownMenuItem(
                              value: 'N002',
                              child: Text(_getStartNodeLabel('N002')),
                            ),
                            DropdownMenuItem(
                              value: 'N003',
                              child: Text(_getStartNodeLabel('N003')),
                            ),
                            DropdownMenuItem(
                              value: 'N010',
                              child: Text(_getStartNodeLabel('N010')),
                            ),
                            DropdownMenuItem(
                              value: 'N030',
                              child: Text(_getStartNodeLabel('N030')),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedStartNode = val);
                              if (_selectedDestLocationId != null) {
                                _applyRoute();
                              }
                            }
                          },
                        ),
                        const SizedBox(height: 12),

                        // SWAP BUTTON
                        Center(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            icon: const Icon(Icons.swap_vert, size: 18),
                            label: const Text('Swap'),
                            onPressed: () {
                              if (selectedLoc != null) {
                                setState(() {
                                  final oldStart = _selectedStartNode;
                                  _selectedStartNode = selectedLoc!.nodeId;
                                  // Switch to a known start as dest
                                  _selectedDestLocationId =
                                      oldStart == 'N001' ? 'MAIN_GATE' : 'COMPUTER_LAB';
                                });
                                _applyRoute();
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 4),

                        // TO
                        const Text(
                          'TO',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.blueGrey,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: safeSelectedDestinationId,
                          hint: const Text('Search destination...'),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(
                              Icons.location_on,
                              color: Colors.redAccent,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: dropdownLocations.map((loc)  {
                            return DropdownMenuItem(
                              value: loc.id,
                              child: Text('${loc.name} (${loc.buildingName})'),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedDestLocationId = val);
                              _applyRoute();
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Destination Summary (Section 5)
                if (selectedLoc != null && route != null) ...[
                  Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Colors.blue.shade100),
                    ),
                    color: const Color(0xFFF7FAFD),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0F4C81),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.near_me,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Destination',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.blueGrey,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      selectedLoc.name,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF0F4C81),
                                      ),
                                    ),
                                    Text(
                                      '${selectedLoc.buildingName} • Floor ${selectedLoc.floor}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 28),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              Column(
                                children: [
                                  const Text(
                                    'Estimated Distance',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.blueGrey,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${route.distance.toInt()} m',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F4C81),
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                height: 36,
                                width: 1,
                                color: Colors.grey.shade300,
                              ),
                              Column(
                                children: [
                                  const Text(
                                    'Estimated Walking Time',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.blueGrey,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${route.estimatedMinutes} min',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F4C81),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Route Waypoints Preview
                          if (route.instructions.isNotEmpty) ...[
                            const Text(
                              'Turn-by-Turn Route',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            for (int i = 0; i < route.instructions.length; i++)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${i + 1}. ',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF0F4C81),
                                        fontSize: 12,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        route.instructions[i],
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Open 3D Navigation Action Button
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F4C81),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.view_in_ar, size: 22),
                    label: const Text(
                      'Open 3D Navigation',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    onPressed: _open3DNavigation,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

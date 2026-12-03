import 'package:flutter/material.dart';

import '../controllers/restaurant_controller.dart';
import '../theme.dart';
import '../utils/validators.dart';

/// Form with validation. Values are saved on the device.
class PreferencesScreen extends StatefulWidget {
  final RestaurantController controller;
  const PreferencesScreen({super.key, required this.controller});

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _distanceField;
  late bool _veganOnly;

  @override
  void initState() {
    super.initState();
    final prefs = widget.controller.preferences;
    _distanceField = TextEditingController(
      text: prefs.maxDistanceKm.toString(),
    );
    _veganOnly = prefs.veganOnly;
  }

  @override
  void dispose() {
    _distanceField.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final messenger = ScaffoldMessenger.of(context);
    await widget.controller.updatePreferences(
      widget.controller.preferences.copyWith(
        veganOnly: _veganOnly,
        maxDistanceKm: parseDistance(_distanceField.text),
      ),
    );
    messenger.showSnackBar(const SnackBar(content: Text('Preferences saved')));
  }

  Future<void> _confirmClearFavorites() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all favourites?'),
        content: const Text(
          'This removes every saved place. '
          'It cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.clearFavorites();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Favourites cleared')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Text(
              'Preferences',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            const Text(
              'Saved on this device and used to filter the list.',
              style: TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Only places with vegan options'),
              value: _veganOnly,
              onChanged: (v) => setState(() => _veganOnly = v),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _distanceField,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Maximum distance (km)',
                helperText: 'Between 0.1 and 20 km',
                border: OutlineInputBorder(),
              ),
              validator: validateMaxDistance,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _save, child: const Text('Save')),
            const SizedBox(height: 32),
            const Divider(),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.info_outline),
              title: Text('About the data'),
              subtitle: Text(
                'Menus, prices and ratings are simulated demo data for '
                'this university project. Your location is only used to '
                'calculate distances and is never stored.',
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Clear all favourites'),
              onTap: _confirmClearFavorites,
            ),
          ],
        ),
      ),
    );
  }
}

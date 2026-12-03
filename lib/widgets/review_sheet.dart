import 'package:flutter/material.dart';

import '../models/personal_review.dart';
import '../utils/validators.dart';

/// Bottom sheet form to add or edit the user's own review.
/// Returns the new [PersonalReview] with Navigator.pop, or null if cancelled.
class ReviewSheet extends StatefulWidget {
  final String restaurantName;
  final PersonalReview? initial;

  const ReviewSheet({super.key, required this.restaurantName, this.initial});

  static Future<PersonalReview?> show(
    BuildContext context, {
    required String restaurantName,
    PersonalReview? initial,
  }) {
    return showModalBottomSheet<PersonalReview>(
      context: context,
      isScrollControlled: true, // lets the sheet move above the keyboard
      showDragHandle: true,
      builder: (_) =>
          ReviewSheet(restaurantName: restaurantName, initial: initial),
    );
  }

  @override
  State<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<ReviewSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _note;
  late int _stars;
  String? _starsError;

  @override
  void initState() {
    super.initState();
    _stars = widget.initial?.stars ?? 0;
    _note = TextEditingController(text: widget.initial?.note ?? '');
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final starsError = validateStars(_stars);
    setState(() => _starsError = starsError);
    final formOk = _formKey.currentState!.validate();
    if (starsError != null || !formOk) return;
    Navigator.pop(
      context,
      PersonalReview(
        stars: _stars,
        note: _note.text.trim(),
        date: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your review of ${widget.restaurantName}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    tooltip: '$i star${i > 1 ? 's' : ''}',
                    onPressed: () => setState(() {
                      _stars = i;
                      _starsError = null;
                    }),
                    icon: Icon(
                      i <= _stars ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 32,
                    ),
                  ),
              ],
            ),
            if (_starsError != null)
              Text(
                _starsError!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                ),
              ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _note,
              maxLines: 3,
              maxLength: maxReviewLength,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'e.g. Big portions, a bit salty',
                border: OutlineInputBorder(),
              ),
              validator: validateReviewNote,
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                child: const Text('Save review'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

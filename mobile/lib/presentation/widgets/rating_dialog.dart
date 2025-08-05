import 'package:flutter/material.dart';

class RatingDialog extends StatefulWidget {
  final String foodName;
  final Function(int rating, String comment) onRatingSubmitted;

  const RatingDialog({
    super.key,
    required this.foodName,
    required this.onRatingSubmitted,
  });

  @override
  State<RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<RatingDialog> {
  int selectedRating = 0;
  final TextEditingController commentController = TextEditingController();

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Rate ${widget.foodName}',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'How would you rate this food recommendation?',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 16),

          // Star rating
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              final starIndex = index + 1;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedRating = starIndex;
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    starIndex <= selectedRating
                        ? Icons.star
                        : Icons.star_border,
                    color: starIndex <= selectedRating
                        ? Colors.amber
                        : Colors.grey,
                    size: 40,
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 8),

          // Rating description
          Center(
            child: Text(
              _getRatingDescription(selectedRating),
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Comment field
          TextField(
            controller: commentController,
            decoration: const InputDecoration(
              labelText: 'Comments (optional)',
              hintText: 'Tell us what you thought...',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
            maxLength: 200,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: selectedRating > 0
              ? () {
                  widget.onRatingSubmitted(
                    selectedRating,
                    commentController.text.trim(),
                  );
                  Navigator.of(context).pop();
                }
              : null,
          child: const Text('Submit'),
        ),
      ],
    );
  }

  String _getRatingDescription(int rating) {
    switch (rating) {
      case 1:
        return 'Poor - Not recommended';
      case 2:
        return 'Fair - Could be better';
      case 3:
        return 'Good - Decent choice';
      case 4:
        return 'Very Good - Great option';
      case 5:
        return 'Excellent - Loved it!';
      default:
        return 'Tap a star to rate';
    }
  }
}

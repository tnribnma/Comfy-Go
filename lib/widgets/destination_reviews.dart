import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_spacing.dart';
import '../core/utils/feedback.dart';
import '../core/utils/formatters.dart';
import '../data/models/destination.dart';
import '../data/services/api_client.dart';
import '../state/auth_provider.dart';
import 'app_surface.dart';
import 'section_header.dart';

class DestinationReviews extends StatefulWidget {
  const DestinationReviews({super.key, required this.destination});

  final Destination destination;

  @override
  State<DestinationReviews> createState() => _DestinationReviewsState();
}

class _DestinationReviewsState extends State<DestinationReviews> {
  List<Review> _reviews = const [];
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final json = await context.read<ApiClient>().get(
        '/api/destinations/${widget.destination.id}/reviews',
      );
      if (!mounted) return;
      setState(() {
        _reviews = (json as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(Review.fromJson)
            .toList();
        _error = null;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    }
  }

  Future<void> _writeReview() async {
    if (!context.read<AuthProvider>().isAuthenticated) {
      showAppSnackBar(context, 'Sign in to share your review.');
      return;
    }

    final draft = await showDialog<_ReviewDraft>(
      context: context,
      builder: (_) => _ReviewDialog(destinationName: widget.destination.name),
    );
    if (draft == null || !mounted) return;

    setState(() => _saving = true);
    try {
      final json = await context.read<ApiClient>().post(
        '/api/destinations/${widget.destination.id}/reviews',
        body: {'rating': draft.rating, 'body': draft.body},
      );
      if (!mounted) return;
      setState(() {
        _reviews = (json as List? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(Review.fromJson)
            .toList();
        _saving = false;
      });
      showAppSnackBar(context, 'Thanks for sharing your review');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showAppSnackBar(context, error.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Traveller reviews',
          actionLabel: _saving ? null : 'Write a review',
          onAction: _saving ? null : _writeReview,
        ),
        const SizedBox(height: AppSpacing.md),
        if (_loading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_reviews.isEmpty)
          AppSurface(
            child: Text(
              _error ??
                  'No reviews yet. Be the first to share how this place felt.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          )
        else
          AppSurface(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xs,
            ),
            child: Column(
              children: [
                for (var i = 0; i < _reviews.length; i++) ...[
                  if (i > 0) const Divider(),
                  _ReviewTile(review: _reviews[i]),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Text(
              Formatters.initials(review.userName),
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        review.userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    Text(
                      Formatters.shortDate(review.createdAt),
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                _Stars(rating: review.rating),
                if (review.body.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    review.body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.5,
                    ),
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

class _Stars extends StatelessWidget {
  const _Stars({required this.rating});

  final int rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 5; i++)
          Icon(
            i < rating ? Icons.star_rounded : Icons.star_border_rounded,
            size: 14,
            color: const Color(0xFFE0A02C),
          ),
      ],
    );
  }
}

class _ReviewDraft {
  const _ReviewDraft({required this.rating, required this.body});

  final int rating;
  final String body;
}

class _ReviewDialog extends StatefulWidget {
  const _ReviewDialog({required this.destinationName});

  final String destinationName;

  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  final _controller = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text('Review ${widget.destinationName}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  tooltip: '$i star${i == 1 ? '' : 's'}',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => setState(() => _rating = i),
                  icon: Icon(
                    i <= _rating
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: const Color(0xFFE0A02C),
                    size: 28,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLines: 4,
            maxLength: 600,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'What should other travellers know?',
            ),
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(
            _ReviewDraft(rating: _rating, body: _controller.text.trim()),
          ),
          child: const Text('Post review'),
        ),
      ],
    );
  }
}

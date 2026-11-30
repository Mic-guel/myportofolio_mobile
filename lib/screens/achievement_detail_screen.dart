import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/achievement.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

class AchievementDetailScreen extends StatefulWidget {
  const AchievementDetailScreen({required this.achievement, super.key});

  final Achievement achievement;

  @override
  State<AchievementDetailScreen> createState() =>
      _AchievementDetailScreenState();
}

class _AchievementDetailScreenState extends State<AchievementDetailScreen> {
  late Achievement _achievement;
  bool _hasChanges = false;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _achievement = widget.achievement;
  }

  bool _isValidHttpUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Future<void> _handleApiException(ApiException e, String action) async {
    if (!mounted) return;
    if (e.statusCode == 401) {
      await context.read<AuthState>().logout();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Session expired. Please log in again.'),
          ),
        );
      await ensureLoggedIn(context);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Failed to $action (${e.statusCode}).')),
        );
    }
  }

  Future<void> _toggleStar() async {
    final id = _achievement.id;
    if (id == null || _isBusy) return;
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final token = context.read<AuthState>().token;
    if (token == null) return;

    setState(() {
      _isBusy = true;
    });

    try {
      final updated = await context.read<ApiClient>().toggleAchievementStar(
        id,
        token: token,
      );
      if (!mounted) return;
      setState(() {
        _achievement = updated;
        _hasChanges = true;
      });
    } on ApiException catch (e) {
      await _handleApiException(e, 'star achievement');
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  Future<void> _showEditDialog() async {
    final id = _achievement.id;
    if (id == null || _isBusy) return;
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final formKey = GlobalKey<FormState>();
    String title = _achievement.title;
    String description = _achievement.description;
    String monthYear = _achievement.monthYear;
    String imageUrl = _achievement.achievementImageUrl;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Achievement'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: title,
                    decoration: const InputDecoration(labelText: 'Title'),
                    onChanged: (value) => title = value,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Title tidak boleh kosong!';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: description,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Description'),
                    onChanged: (value) => description = value,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Description tidak boleh kosong!';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: monthYear,
                    decoration: const InputDecoration(
                      labelText: 'Month & Year (contoh: 11/2026)',
                    ),
                    onChanged: (value) => monthYear = value,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Month & Year tidak boleh kosong!';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: imageUrl,
                    decoration: const InputDecoration(
                      labelText: 'Image URL (Optional)',
                    ),
                    onChanged: (value) => imageUrl = value,
                    validator: (value) {
                      if (value != null &&
                          value.trim().isNotEmpty &&
                          !_isValidHttpUrl(value)) {
                        return 'Masukkan URL gambar yang valid (http/https)!';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    final token = context.read<AuthState>().token;
    if (token == null) return;

    setState(() {
      _isBusy = true;
    });

    try {
      final payload = Achievement(
        title: title.trim(),
        description: description.trim(),
        monthYear: monthYear.trim(),
        achievementImageUrl: imageUrl.trim(),
      );
      final updated = await context.read<ApiClient>().updateAchievement(
        id,
        payload,
        token: token,
      );
      if (!mounted) return;
      setState(() {
        _achievement = updated;
        _hasChanges = true;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Achievement berhasil diperbarui!')),
        );
    } on ApiException catch (e) {
      await _handleApiException(e, 'update achievement');
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  Future<void> _confirmDelete() async {
    final id = _achievement.id;
    if (id == null || _isBusy) return;
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Achievement?'),
          content: Text(
            'Apakah kamu yakin ingin menghapus "${_achievement.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    final token = context.read<AuthState>().token;
    if (token == null) return;

    setState(() {
      _isBusy = true;
    });

    try {
      await context.read<ApiClient>().deleteAchievement(id, token: token);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Achievement berhasil dihapus!')),
        );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      await _handleApiException(e, 'delete achievement');
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, _hasChanges);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _achievement.title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              tooltip: 'Star Achievement',
              onPressed: _isBusy ? null : _toggleStar,
              icon: Icon(
                _achievement.isStarred ? Icons.star : Icons.star_border,
                color: _achievement.isStarred ? Colors.amber : Colors.white,
              ),
            ),
            IconButton(
              tooltip: 'Edit Achievement',
              onPressed: _isBusy ? null : _showEditDialog,
              icon: const Icon(Icons.edit),
            ),
            IconButton(
              tooltip: 'Delete Achievement',
              onPressed: _isBusy ? null : _confirmDelete,
              icon: const Icon(Icons.delete),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_achievement.achievementImageUrl.trim().isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    _achievement.achievementImageUrl,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                _achievement.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (_achievement.monthYear.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Date: ${_achievement.monthYear}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                _achievement.description,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              Text(
                'Stars: ${_achievement.starCount}',
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              if (_achievement.starredByNames.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Starred by: ${_achievement.starredByNames}',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

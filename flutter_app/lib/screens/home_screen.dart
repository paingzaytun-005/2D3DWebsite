import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/banner_item.dart';
import '../models/result.dart';
import '../services/api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.apiService});

  final ApiService apiService;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _refreshTimer;
  LotteryResult? _latestResult;
  List<BannerItem> _banners = [];
  bool _loading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAll();
    _refreshTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _refreshResults();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final result = await widget.apiService.fetchLatestResult();
      final banners = await widget.apiService.fetchBanners();
      setState(() {
        _latestResult = result;
        _banners = banners;
      });
    } catch (error) {
      setState(() {
        _errorMessage = error.toString();
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _refreshResults() async {
    try {
      final result = await widget.apiService.fetchLatestResult();
      if (mounted) {
        setState(() {
          _latestResult = result;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Unable to refresh results.';
        });
      }
    }
  }

  BannerItem? _bannerFor(String placement) {
    for (final banner in _banners) {
      if (banner.placement == placement) {
        return banner;
      }
    }
    return null;
  }

  Future<void> _openBanner(BannerItem banner) async {
    final uri = Uri.parse(banner.redirectUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topBanner = _bannerFor('top');
    final bottomBanner = _bannerFor('bottom');

    return RefreshIndicator(
      onRefresh: _loadAll,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (topBanner != null) _BannerSlot(banner: topBanner, onTap: _openBanner),
          const SizedBox(height: 16),
          Text(
            'Today\'s Results',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_errorMessage != null)
            Text(_errorMessage!, style: const TextStyle(color: Colors.red))
          else if (_latestResult != null)
            _ResultCard(result: _latestResult!)
          else
            const Text('No data available yet.'),
          const SizedBox(height: 24),
          if (bottomBanner != null)
            _BannerSlot(banner: bottomBanner, onTap: _openBanner),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final LotteryResult result;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('2D Result', style: Theme.of(context).textTheme.titleMedium),
            Text(result.result2d, style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 12),
            Text('3D Result', style: Theme.of(context).textTheme.titleMedium),
            Text(result.result3d, style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 12),
            Text(
              'SET Index: ${result.snapshot.setIndex.toStringAsFixed(2)}',
            ),
            Text(
              'SET Value: ${result.snapshot.setValue.toStringAsFixed(2)}',
            ),
            Text(
              'Updated: ${result.snapshot.capturedAt.toLocal()}',
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerSlot extends StatelessWidget {
  const _BannerSlot({required this.banner, required this.onTap});

  final BannerItem banner;
  final Future<void> Function(BannerItem) onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(banner),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          banner.imageUrl,
          height: 80,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              height: 80,
              color: Colors.grey.shade200,
              alignment: Alignment.center,
              child: const Text('Banner unavailable'),
            );
          },
        ),
      ),
    );
  }
}

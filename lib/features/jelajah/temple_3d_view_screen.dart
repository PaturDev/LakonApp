import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/candi_3d_data.dart';
import '../../widgets/lakon_asset_icon.dart';
import 'temple_monograph_screen.dart';
import 'widgets/glb_chamber_viewer.dart';
import 'widgets/glb_hybrid_viewer.dart';

const List<String> kLoraFallback = ['Georgia', 'serif'];
const List<String> kInterFallback = ['Roboto', 'sans-serif'];

class Temple3DViewScreen extends StatefulWidget {
  final Candi3DItem temple;
  final VoidCallback? onBack;

  const Temple3DViewScreen({
    super.key,
    required this.temple,
    this.onBack,
  });

  @override
  State<Temple3DViewScreen> createState() => _Temple3DViewScreenState();
}

class _Temple3DViewScreenState extends State<Temple3DViewScreen> {
  double _rotX = 0.12;
  double _rotY = -0.35;

  bool _isInteriorMode = false;
  bool _isInfoExpanded = false;
  String? _selectedArcaId;
  String? _selectedHotspotId;
  int _loadProgress = 0;
  bool _isModelLoaded = false;
  String? _loadError;
  int _reloadToken = 0;

  void _openHistoryScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TempleMonographScreen(
          initialTempleId: widget.temple.id,
          type: MonographType.sejarah,
        ),
      ),
    );
  }

  void _switchInteriorMode(bool interior, {String? focusArcaId}) {
    if (_isInteriorMode == interior && focusArcaId == null) return;
    HapticFeedback.selectionClick();
    setState(() {
      _isInteriorMode = interior;
      _isInfoExpanded = false;
      _selectedArcaId = interior ? focusArcaId : null;
      _selectedHotspotId = null;
      _isModelLoaded = false;
      _loadProgress = 0;
      _loadError = null;
    });
  }

  void _selectHotspot(String? hotspotId) {
    HapticFeedback.selectionClick();
    setState(() {
      _isInfoExpanded = false;
      if (hotspotId == null || _selectedHotspotId == hotspotId) {
        _selectedHotspotId = null;
      } else {
        _selectedHotspotId = hotspotId;
      }
    });
  }

  void _selectArca(String? arcaId) {
    HapticFeedback.selectionClick();
    setState(() {
      _isInfoExpanded = false;
      if (arcaId == null || _selectedArcaId == arcaId) {
        _selectedArcaId = null;
      } else {
        _selectedArcaId = arcaId;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.temple;
    final hasInterior = item.hasInteriorArca;
    final hasGlb = item.hasRealGlb;

    Candi3DArca? selectedArca;
    if (_isInteriorMode && hasInterior && _selectedArcaId != null) {
      for (final a in item.interiorArcas) {
        if (a.id == _selectedArcaId) {
          selectedArca = a;
          break;
        }
      }
    }

    Candi3DHotspot? selectedHotspot;
    if (!_isInteriorMode && _selectedHotspotId != null) {
      for (final h in item.exteriorHotspots) {
        if (h.id == _selectedHotspotId) {
          selectedHotspot = h;
          break;
        }
      }
    }

    final hasActiveFocus =
        _isInteriorMode ? _selectedArcaId != null : _selectedHotspotId != null;
    final isDesktop = MediaQuery.sizeOf(context).width >= 900;

    final Widget canvasArea = hasGlb
        ? Stack(
            children: [
              Positioned.fill(
                child: (_isInteriorMode && hasInterior)
                    ? GlbChamberViewer(
                        key: ValueKey('chamber_${item.id}_$_reloadToken'),
                        arcas: item.interiorArcas,
                        selectedArcaId: _selectedArcaId,
                        onProgress: (pct) {
                          if (!mounted) return;
                          setState(() {
                            _loadProgress = pct.clamp(0, 100);
                          });
                        },
                        onLoaded: () {
                          if (!mounted) return;
                          setState(() {
                            _isModelLoaded = true;
                            _loadProgress = 100;
                            _loadError = null;
                          });
                        },
                        onError: (err) {
                          if (!mounted) return;
                          setState(() {
                            _loadError = err;
                          });
                        },
                        onArcaSelected: (arcaId) {
                          if (!mounted) return;
                          HapticFeedback.selectionClick();
                          setState(() {
                            _isInfoExpanded = false;
                            _selectedArcaId = arcaId;
                          });
                        },
                      )
                    : GlbHybridViewer(
                        key: ValueKey('ext_${item.modelUrl}_$_reloadToken'),
                        src: item.modelUrl ?? Candi3DItem.borobudurGlbUrl,
                        alt: 'Model 3D ${item.name}',
                        isActive: true,
                        hotspots: item.exteriorHotspots,
                        selectedHotspotId: _selectedHotspotId,
                        onProgress: (pct) {
                          if (!mounted) return;
                          setState(() {
                            _loadProgress = pct.clamp(0, 100);
                          });
                        },
                        onLoaded: () {
                          if (!mounted) return;
                          setState(() {
                            _isModelLoaded = true;
                            _loadProgress = 100;
                            _loadError = null;
                          });
                        },
                        onError: (err) {
                          if (!mounted) return;
                          setState(() {
                            _loadError = err;
                          });
                        },
                        onHotspotSelected: (id) {
                          if (!mounted) return;
                          HapticFeedback.selectionClick();
                          setState(() {
                            _isInfoExpanded = false;
                            _selectedHotspotId = id;
                          });
                        },
                      ),
              ),
              if (!_isModelLoaded && _loadError == null)
                Positioned(
                  top: 12,
                  left: 16,
                  right: 16,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1713).withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 13,
                            height: 13,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFFE8C868),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isInteriorMode
                                ? 'Menyiapkan bilik & ${item.interiorArcas.length} arca... $_loadProgress%'
                                : 'Memuat model 3D... $_loadProgress%',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kInterFallback,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFE8C868),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (_loadError != null)
                Positioned(
                  top: 16,
                  left: 20,
                  right: 20,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3E2926),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color:
                              const Color(0xFFD99E9E).withValues(alpha: 0.55),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.wifi_off_rounded,
                            size: 16,
                            color: Color(0xFFE8B8C0),
                          ),
                          const SizedBox(width: 8),
                          const Flexible(
                            child: Text(
                              'Model 3D gagal dimuat. Periksa koneksi internet.',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: kInterFallback,
                                fontSize: 11,
                                color: Color(0xFFF6F2EA),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _loadError = null;
                                _loadProgress = 0;
                                _isModelLoaded = false;
                                _reloadToken++;
                              });
                            },
                            child: const Text(
                              'Muat Ulang',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: kInterFallback,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFE8C868),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          )
        : _buildInteractive3DPlaceholder(item);

    return Scaffold(
      backgroundColor: const Color(0xFF332D28),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF332D28),
              Color(0xFF40382F),
              Color(0xFF2A241F),
            ],
            stops: [0.0, 0.48, 0.95],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // 1. Top Header Bar
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1680),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      isDesktop ? 32 : 16,
                      10,
                      isDesktop ? 32 : 16,
                      6,
                    ),
                    child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (_isInteriorMode) {
                          _switchInteriorMode(false);
                        } else if (widget.onBack != null) {
                          widget.onBack!();
                        } else {
                          Navigator.pop(context);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141210).withValues(alpha: 0.85),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF4A423A).withValues(alpha: 0.5),
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFFF6F2EA),
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141210).withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!_isInteriorMode && hasGlb)
                              const LakonAssetIcon(
                                LakonAssetIcon.threeD,
                                size: 14,
                                color: Color(0xFFE8C868),
                              )
                            else
                              Icon(
                                _isInteriorMode
                                    ? Icons.auto_awesome_outlined
                                    : Icons.hourglass_top_rounded,
                                size: 14,
                                color: _isInteriorMode
                                    ? const Color(0xFFE8C868)
                                    : const Color(0xFFC5BCB2),
                              ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                _isInteriorMode
                                    ? 'Bilik Dalam · ${item.interiorArcas.length} Arca 3D'
                                    : (hasGlb
                                        ? 'Model 3D Interaktif'
                                        : 'Pratinjau Arsitektur 3D'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: kInterFallback,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: hasGlb
                                      ? const Color(0xFFE8C868)
                                      : const Color(0xFFC5BCB2),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: hasActiveFocus
                          ? () => _isInteriorMode
                              ? _selectArca(null)
                              : _selectHotspot(null)
                          : null,
                      child: Opacity(
                        opacity: hasActiveFocus ? 1.0 : 0.0,
                        child: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: const Color(0xFF141210).withValues(alpha: 0.85),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.center_focus_strong_rounded,
                            color: Color(0xFFE8C868),
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
                ),
              ),

              // 1b. Switcher Eksterior vs Bilik Dalam (Sliding Pill Smooth)
              if (hasInterior && hasGlb)
                Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isDesktop ? 460 : double.infinity,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                      child: Container(
                    height: 44,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1A16).withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Stack(
                      children: [
                        AnimatedAlign(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          alignment: _isInteriorMode
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: 0.5,
                            heightFactor: 1.0,
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8C868),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _switchInteriorMode(false),
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      LakonAssetIcon(
                                        LakonAssetIcon.threeD,
                                        size: 14,
                                        color: !_isInteriorMode
                                            ? const Color(0xFF211B14)
                                            : const Color(0xFFD9C9A8),
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: AnimatedDefaultTextStyle(
                                          duration:
                                              const Duration(milliseconds: 220),
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontFamilyFallback: kInterFallback,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: !_isInteriorMode
                                                ? const Color(0xFF211B14)
                                                : const Color(0xFFD9C9A8),
                                          ),
                                          child: const Text(
                                            'Eksterior Candi',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _switchInteriorMode(true),
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.auto_awesome_outlined,
                                        size: 14,
                                        color: _isInteriorMode
                                            ? const Color(0xFF211B14)
                                            : const Color(0xFFD9C9A8),
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: AnimatedDefaultTextStyle(
                                          duration:
                                              const Duration(milliseconds: 220),
                                          style: TextStyle(
                                            fontFamily: 'Inter',
                                            fontFamilyFallback: kInterFallback,
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: _isInteriorMode
                                                ? const Color(0xFF211B14)
                                                : const Color(0xFFD9C9A8),
                                          ),
                                          child: Text(
                                            'Bilik Dalam (${item.interiorArcas.length} Arca)',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                  ),
                ),

              // 2. Area Kanvas 3D & Kartu Info (Side-by-Side di Desktop Web >= 900px)
              Expanded(
                child: isDesktop
                    ? Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1680),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(32, 8, 32, 20),
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 65,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: canvasArea,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 20),
                                SizedBox(
                                  width: 370,
                                  child: Align(
                                    alignment: Alignment.center,
                                    child: _buildBottomInfoCard(
                                      item: item,
                                      hasGlb: hasGlb,
                                      selectedArca: selectedArca,
                                      selectedHotspot: selectedHotspot,
                                      isSidePanel: true,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          Expanded(child: canvasArea),
                          _buildBottomInfoCard(
                            item: item,
                            hasGlb: hasGlb,
                            selectedArca: selectedArca,
                            selectedHotspot: selectedHotspot,
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInteractive3DPlaceholder(Candi3DItem item) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final shortest = math.min(constraints.maxWidth, constraints.maxHeight);
        final cardSize = (shortest * 0.54).clamp(168.0, 260.0);
        final glowSize = (cardSize * 1.22).clamp(210.0, 310.0);

        return GestureDetector(
          onPanUpdate: (details) {
            setState(() {
              _rotY += details.delta.dx * 0.01;
              _rotX -= details.delta.dy * 0.01;
              _rotX = _rotX.clamp(-0.4, 0.4);
            });
          },
          child: Container(
            color: Colors.transparent,
            width: double.infinity,
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: glowSize,
                          height: glowSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                const Color(0xFFB89A59).withValues(alpha: 0.16),
                                const Color(0xFF5C4E3D).withValues(alpha: 0.12),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.0015)
                            ..rotateX(_rotX)
                            ..rotateY(_rotY),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: cardSize,
                                height: cardSize,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF28231E)
                                      .withValues(alpha: 0.9),
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF120F0C)
                                          .withValues(alpha: 0.55),
                                      blurRadius: 28,
                                      offset: const Offset(0, 16),
                                    ),
                                  ],
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    item.imageUrl.startsWith('assets/')
                                        ? Image.asset(
                                            item.imageUrl,
                                            fit: BoxFit.contain,
                                            errorBuilder: (_, _, _) =>
                                                Container(
                                              color: const Color(0xFF2E2722),
                                              child: const Center(
                                                child: LakonAssetIcon(
                                                  LakonAssetIcon.threeD,
                                                  size: 56,
                                                  color: Color(0xFFB89A59),
                                                ),
                                              ),
                                            ),
                                          )
                                        : Image.network(
                                            item.imageUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) =>
                                                Container(
                                              color: const Color(0xFF2E2722),
                                              child: const Center(
                                                child: LakonAssetIcon(
                                                  LakonAssetIcon.threeD,
                                                  size: 56,
                                                  color: Color(0xFFB89A59),
                                                ),
                                              ),
                                            ),
                                          ),
                                    CustomPaint(
                                      painter: _IsometricGridPainter(),
                                    ),
                                    Positioned.fill(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.transparent,
                                              const Color(0xFF1D1814)
                                                  .withValues(alpha: 0.78),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 12,
                                      left: 12,
                                      right: 12,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.name,
                                            style: const TextStyle(
                                              fontFamily: 'Lora',
                                              fontFamilyFallback: kLoraFallback,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFFF6F2EA),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item.region,
                                            style: const TextStyle(
                                              fontFamily: 'Inter',
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFFE8C868),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                              Container(
                                width: cardSize * 0.76,
                                height: 18,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(100),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black
                                          .withValues(alpha: 0.45),
                                      blurRadius: 18,
                                      spreadRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF211C18).withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.architecture_rounded,
                          color: Color(0xFFE8C868),
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Digitalisasi Model 3D Sedang Berjalan',
                                style: TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: kInterFallback,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFF6F2EA),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Untuk ${item.name}, kamu dapat mengamati pratinjau arsitektur isometrik di atas.',
                                style: const TextStyle(
                                  fontFamily: 'Inter',
                                  fontFamilyFallback: kInterFallback,
                                  fontSize: 10.5,
                                  height: 1.35,
                                  color: Color(0xFFC5BCB2),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInteractiveFocusStrip(Candi3DItem item) {
    final bool isInterior = _isInteriorMode && item.hasInteriorArca;
    final items = isInterior
        ? item.interiorArcas
            .map((a) => (
                  id: a.id,
                  label: a.shortLabel.trim().isNotEmpty ? a.shortLabel : a.name,
                  isSelected: a.id == _selectedArcaId,
                ))
            .toList()
        : item.exteriorHotspots
            .map((h) => (
                  id: h.id,
                  label: h.label,
                  isSelected: h.id == _selectedHotspotId,
                ))
            .toList();

    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Icon(
              Icons.touch_app_rounded,
              size: 13.5,
              color: Color(0xFFE8C868),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                isInterior
                    ? 'Ketuk arca di ruang 3D atau pilih langsung:'
                    : 'Ketuk titik di model 3D atau pilih bagian:',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontFamilyFallback: kInterFallback,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFE5CFA4),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: items.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(right: 7),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Material(
                    color: entry.isSelected
                        ? const Color(0xFFE8C868)
                        : const Color(0xFF231E19),
                    borderRadius: BorderRadius.circular(6),
                    child: InkWell(
                      key: ValueKey('focus_chip_${entry.id}'),
                      borderRadius: BorderRadius.circular(6),
                      onTap: () => isInterior
                          ? _selectArca(entry.id)
                          : _selectHotspot(entry.id),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: entry.isSelected
                                    ? const Color(0xFF211B14)
                                    : const Color(0xFFE8C868),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              entry.label,
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: kInterFallback,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: entry.isSelected
                                    ? const Color(0xFF211B14)
                                    : const Color(0xFFF3ECE0),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomInfoCard({
    required Candi3DItem item,
    required bool hasGlb,
    required Candi3DArca? selectedArca,
    required Candi3DHotspot? selectedHotspot,
    bool isSidePanel = false,
  }) {
    final String badgeLeft;
    final String badgeRight;
    final String titleText;
    final String bodyText;

    if (_isInteriorMode) {
      if (selectedArca != null) {
        badgeLeft = selectedArca.positionLabel;
        badgeRight = selectedArca.roleTitle;
        titleText = selectedArca.name;
        bodyText = selectedArca.description;
      } else {
        badgeLeft = 'BILIK DALAM · ${item.interiorArcas.length} ARCA 3D';
        badgeRight = item.interiorSubtitle ?? 'Ruang Suci Candi';
        titleText = item.interiorTitle ?? 'Bilik Utama ${item.name}';
        bodyText = item.interiorDescription ?? item.description;
      }
    } else if (selectedHotspot != null) {
      badgeLeft = 'BAGIAN TERPILIH';
      badgeRight = selectedHotspot.subtitle;
      titleText = selectedHotspot.label;
      bodyText = selectedHotspot.description;
    } else {
      badgeLeft = item.region;
      badgeRight = item.categoryEra;
      titleText = item.name;
      bodyText = item.description;
    }

    final showPortalButton = selectedHotspot != null &&
        selectedHotspot.isInteriorPortal &&
        item.hasInteriorArca &&
        !_isInteriorMode;

    final hasResetChip =
        _isInteriorMode ? selectedArca != null : selectedHotspot != null;
    final infoKey =
        '${_isInteriorMode ? 'in' : 'ex'}_${selectedArca?.id ?? selectedHotspot?.id ?? 'overview'}';
    final isLongBody = bodyText.length > 96;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF302B27),
        borderRadius: isSidePanel
            ? BorderRadius.circular(8)
            : const BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: Column(
                    key: ValueKey(infoKey),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              badgeLeft,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: kInterFallback,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.7,
                                color: Color(0xFFE5B94E),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              badgeRight,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: kInterFallback,
                                fontSize: 10.5,
                                color: Color(0xFFB0A79E),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              titleText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Lora',
                                fontFamilyFallback: kLoraFallback,
                                fontSize: 19.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFF6F2EA),
                              ),
                            ),
                          ),
                          if (hasResetChip)
                            GestureDetector(
                              onTap: () => _isInteriorMode
                                  ? _selectArca(null)
                                  : _selectHotspot(null),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF231E19),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Reset Fokus',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontFamilyFallback: kInterFallback,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFFE8C868),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (hasGlb &&
                          ((_isInteriorMode && item.hasInteriorArca) ||
                              (!_isInteriorMode &&
                                  item.exteriorHotspots.isNotEmpty))) ...[
                        _buildInteractiveFocusStrip(item),
                        const SizedBox(height: 8),
                      ],
                      Text(
                        bodyText,
                        maxLines: _isInfoExpanded ? 6 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontFamilyFallback: kInterFallback,
                          fontSize: 12,
                          height: 1.42,
                          color: Color(0xFFD2C9BE),
                        ),
                      ),
                      if (isLongBody)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: GestureDetector(
                            onTap: () => setState(
                              () => _isInfoExpanded = !_isInfoExpanded,
                            ),
                            child: Text(
                              _isInfoExpanded
                                  ? 'Tampilkan ringkas ▲'
                                  : 'Selengkapnya ▼',
                              style: const TextStyle(
                                fontFamily: 'Inter',
                                fontFamilyFallback: kInterFallback,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFE8C868),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              Row(
                children: [
                  if (showPortalButton) ...[
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _switchInteriorMode(
                          true,
                          focusArcaId: selectedHotspot.portalArcaId,
                        ),
                        icon: const Icon(Icons.door_front_door_outlined,
                            size: 18),
                        label: Text(
                          selectedHotspot.portalArcaId != null
                              ? 'Lihat Arca · ${selectedHotspot.label}'
                              : 'Masuk ke Bilik Dalam (${item.interiorArcas.length} Arca)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE5B94E),
                          foregroundColor: const Color(0xFF211B14),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          elevation: 0,
                          textStyle: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kInterFallback,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ] else if (_isInteriorMode) ...[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _switchInteriorMode(false),
                        icon: const Icon(Icons.layers_outlined,
                            size: 17),
                        label: const Text('Eksterior Candi'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFE8C868),
                          backgroundColor: const Color(0xFF25201B),
                          side: BorderSide.none,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          textStyle: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kInterFallback,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _openHistoryScreen,
                        icon: const Icon(Icons.menu_book_outlined, size: 17),
                        label: const Text('Baca Sejarah'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFB89A59),
                          foregroundColor: const Color(0xFF241E17),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          elevation: 0,
                          textStyle: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kInterFallback,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    if (item.hasInteriorArca && hasGlb) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _switchInteriorMode(true),
                          icon:
                              const Icon(Icons.auto_awesome_outlined, size: 17),
                          label: const Text('Masuk Bilik Dalam'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFE8C868),
                            backgroundColor: const Color(0xFF25201B),
                            side: BorderSide.none,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            textStyle: const TextStyle(
                              fontFamily: 'Inter',
                              fontFamilyFallback: kInterFallback,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _openHistoryScreen,
                        icon: const Icon(Icons.menu_book_outlined, size: 17),
                        label: Text(item.hasInteriorArca
                            ? 'Baca Sejarah'
                            : 'Baca Sejarah Lengkap'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFB89A59),
                          foregroundColor: const Color(0xFF241E17),
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          elevation: 0,
                          textStyle: const TextStyle(
                            fontFamily: 'Inter',
                            fontFamilyFallback: kInterFallback,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IsometricGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFE5C158).withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    for (double i = -size.width; i < size.width * 2; i += 28) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i + size.height * 0.6, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

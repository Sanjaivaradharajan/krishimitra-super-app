import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/services/product_service.dart';
import '../../core/theme/app_colors.dart';
import '../../models/product_model.dart';
import '../../providers/auth_provider.dart';

/// Full-detail view of a single marketplace listing, loaded live from
/// Firestore by [productId]. Shows a contact-seller action for
/// buyers, and a delete action for the listing's own seller.
class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _productService = ProductService();
  final PageController _pageController = PageController();
  int _currentImage = 0;
  bool _isDeleting = false;

  Future<void> _contactSeller(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open dialer. Seller phone: $phone')),
      );
    }
  }

  Future<void> _confirmDelete(ProductModel product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this listing?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _isDeleting = true);
    try {
      await _productService.deleteProduct(product.id);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete listing: $e')),
      );
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUid = context.watch<AuthProvider>().userModel?.uid;

    return Scaffold(
      body: FutureBuilder<ProductModel?>(
        future: _productService.getProduct(widget.productId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final product = snapshot.data;
          if (product == null) {
            return const Center(child: Text('This listing is no longer available.'));
          }

          final isOwner = currentUid != null && currentUid == product.sellerId;

          return SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildImageCarousel(product),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.of(context).maybePop(),
                              icon: const Icon(Icons.arrow_back),
                              style: IconButton.styleFrom(backgroundColor: AppColors.lightCard),
                            ),
                            const Spacer(),
                            if (isOwner)
                              IconButton(
                                onPressed: _isDeleting ? null : () => _confirmDelete(product),
                                icon: _isDeleting
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Icon(Icons.delete_outline, color: AppColors.error),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          product.name,
                          style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          product.category,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.primaryGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          '₹${product.price.toStringAsFixed(0)} / ${product.unit}',
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Available: ${product.quantity.toStringAsFixed(0)} ${product.unit}',
                          style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondaryLight),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 18, color: AppColors.textSecondaryLight),
                            const SizedBox(width: 6),
                            Text(product.location, style: GoogleFonts.poppins(fontSize: 13.5)),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text('Description', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        Text(
                          product.description,
                          style: GoogleFonts.poppins(fontSize: 13.5, height: 1.5, color: AppColors.textSecondaryLight),
                        ),
                        const SizedBox(height: 24),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor: AppColors.primaryGreen.withValues(alpha: 0.12),
                                  child: Text(
                                    product.sellerName.isNotEmpty
                                        ? product.sellerName[0].toUpperCase()
                                        : 'S',
                                    style: GoogleFonts.poppins(
                                      color: AppColors.primaryGreen,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.sellerName.isEmpty ? 'Seller' : product.sellerName,
                                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                                      ),
                                      Text(
                                        'Seller',
                                        style: GoogleFonts.poppins(fontSize: 11.5, color: AppColors.textSecondaryLight),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (!isOwner)
                          ElevatedButton.icon(
                            onPressed: () => _contactSeller(product.sellerPhone),
                            icon: const Icon(Icons.call_outlined),
                            label: const Text('Contact Seller'),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildImageCarousel(ProductModel product) {
    if (product.imageUrls.isEmpty) {
      return Container(
        height: 260,
        color: AppColors.lightBorder,
        child: const Icon(Icons.image_outlined, size: 48),
      );
    }

    return SizedBox(
      height: 260,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: product.imageUrls.length,
            onPageChanged: (index) => setState(() => _currentImage = index),
            itemBuilder: (context, index) {
              final tag = index == 0 ? 'product_${product.id}' : 'product_${product.id}_$index';
              return Hero(
                tag: tag,
                child: CachedNetworkImage(
                  imageUrl: product.imageUrls[index],
                  fit: BoxFit.cover,
                  width: double.infinity,
                  placeholder: (_, __) => Container(color: AppColors.lightBorder),
                  errorWidget: (_, __, ___) => Container(
                    color: AppColors.lightBorder,
                    child: const Icon(Icons.image_not_supported_outlined),
                  ),
                ),
              );
            },
          ),
          if (product.imageUrls.length > 1)
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  product.imageUrls.length,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentImage == index
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:demiand_ai/core/deep_link/deep_link_service.dart';
import 'package:share_plus/share_plus.dart';

/// Helper class for sharing content from the app
class ShareHelper {
  /// Share a recipe
  static Future<void> shareRecipe({
    required String recipeId,
    required String recipeTitle,
    String? description,
  }) async {
    final link = DeepLinkService.createRecipeLink(recipeId);
    final text = description != null
        ? 'Check out this recipe: $recipeTitle\n\n$description\n\n$link'
        : 'Check out this recipe: $recipeTitle\n\n$link';

    await Share.share(text, subject: recipeTitle);
  }

  /// Share a product
  static Future<void> shareProduct({
    required String productId,
    required String productName,
    String? price,
  }) async {
    final link = DeepLinkService.createProductLink(productId);
    final text = price != null
        ? 'Check out this product: $productName - $price\n\n$link'
        : 'Check out this product: $productName\n\n$link';

    await Share.share(text, subject: productName);
  }

  /// Share a social post
  static Future<void> sharePost({
    required String postId,
    String? caption,
    String? authorName,
  }) async {
    final link = DeepLinkService.createPostLink(postId);
    var text = '';
    if (authorName != null) {
      text = 'Check out this post by $authorName on Demigram\n\n';
    }
    if (caption != null) {
      text += '$caption\n\n';
    }
    text += link;

    await Share.share(text, subject: 'Post on Demigram');
  }

  /// Share cooking mode for a recipe
  static Future<void> shareCookingLink({
    required String recipeId,
    required String recipeTitle,
  }) async {
    final link = DeepLinkService.createCookingLink(recipeId);
    final text = 'Let\'s cook "$recipeTitle" together!\n\n$link';

    await Share.share(text, subject: 'Cook with me: $recipeTitle');
  }

  /// Share the app
  static Future<void> shareApp() async {
    const text =
        'Check out Demiand AI - The Smart Kitchen Assistant!\n\n'
        'Download now: https://demiand.ai/download';

    await Share.share(text, subject: 'Demiand AI - Smart Kitchen Assistant');
  }

  /// Share custom text with optional link
  static Future<void> shareCustom({
    required String text,
    String? subject,
    String? link,
  }) async {
    final shareText = link != null ? '$text\n\n$link' : text;
    await Share.share(shareText, subject: subject);
  }
}

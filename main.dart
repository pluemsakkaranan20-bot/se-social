import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

void main() => runApp(const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MediaFeedPage(),
    ));

enum MediaType { video, image }

class PostItem {
  final String path;
  final MediaType type;
  final bool isLocal;

  PostItem({
    required this.path,
    required this.type,
    required this.isLocal,
  });
}

class MediaFeedPage extends StatefulWidget {
  const MediaFeedPage({super.key});

  @override
  State<MediaFeedPage> createState() => _MediaFeedPageState();
}

class _MediaFeedPageState extends State<MediaFeedPage> {
  final ImagePicker _picker = ImagePicker();
  final PageController _pageController = PageController();

  final List<PostItem> posts = [
    PostItem(
      path: 'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
      type: MediaType.video,
      isLocal: false,
    ),
    PostItem(
      path: 'https://picsum.photos/1080/1920',
      type: MediaType.image,
      isLocal: false,
    ),
  ];

  Future<void> _pickMedia(MediaType type) async {
    XFile? file;
    if (type == MediaType.image) {
      file = await _picker.pickImage(source: ImageSource.gallery);
    } else {
      file = await _picker.pickVideo(source: ImageSource.gallery);
    }

    if (file == null) return;

    setState(() {
      posts.insert(
        0,
        PostItem(path: file!.path, type: type, isLocal: true),
      );
    });

    _pageController.animateToPage(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _showUploadSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.image, color: Colors.white),
              title: const Text('โพสต์รูปภาพ', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _pickMedia(MediaType.image);
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam, color: Colors.white),
              title: const Text('โพสต์วิดีโอ', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _pickMedia(MediaType.video);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        itemCount: posts.length,
        itemBuilder: (context, index) {
          final post = posts[index];
          return post.type == MediaType.video
              ? VideoPostView(post: post)
              : ImagePostView(post: post);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showUploadSheet,
        backgroundColor: Colors.white,
        child: const Icon(Icons.add, color: Colors.black, size: 32),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

class ImagePostView extends StatelessWidget {
  final PostItem post;
  const ImagePostView({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: post.isLocal
          ? Image.file(File(post.path), fit: BoxFit.cover)
          : Image.network(post.path, fit: BoxFit.cover),
    );
  }
}

class VideoPostView extends StatefulWidget {
  final PostItem post;
  const VideoPostView({super.key, required this.post});

  @override
  State<VideoPostView> createState() => _VideoPostViewState();
}

class _VideoPostViewState extends State<VideoPostView> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.post.isLocal
        ? VideoPlayerController.file(File(widget.post.path))
        : VideoPlayerController.networkUrl(Uri.parse(widget.post.path));

    _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
      _controller.setLooping(true);
      _controller.play();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    return GestureDetector(
      onTap: () {
        _controller.value.isPlaying ? _controller.pause() : _controller.play();
      },
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: _controller.value.size.width,
          height: _controller.value.size.height,
          child: VideoPlayer(_controller),
        ),
      ),
    );
  }
}

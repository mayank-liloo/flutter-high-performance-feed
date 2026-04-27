# High-Performance Feed

A highly optimized, infinite-scrolling social feed built with Flutter, Riverpod, and Supabase.

## Architecture & State Management (Riverpod)

The application uses `flutter_riverpod` for robust, reactive state management.
- **FeedNotifier (StateNotifier)**: Manages the `FeedState`, which holds the list of posts, pagination status (`hasMore`), and loading indicators.
- **Optimistic UI**: When a user likes a post, the `FeedNotifier` instantly mutates the local state (`isLikedByMe` toggles, `likeCount` updates) and rebuilds the UI for immediate feedback.
- **Debouncing & Spam Clicker Protection**: To prevent race conditions and excessive backend load (e.g., if a user taps 15 times in 2 seconds), network requests are debounced using a `Timer`. Once the timer fires, the system checks if the local state differs from the last synchronized server state. If there's a net change, it fires the Supabase RPC `toggle_like`. If the user tapped an even number of times, it skips the network request entirely.
- **Offline Revert**: If the debounced RPC call fails (e.g., due to lost network connection), the `catch` block safely catches the error, triggers a global `SnackBar` warning the user, and silently reverts the `FeedState` to the last known synchronized state.

## Performance Optimizations

### 1. GPU Protection (RepaintBoundary)
The assignment required a complex `PostCard` UI with heavy `BoxShadow` and large blur radii. If this widget is rasterized on every frame during scrolling, it will cause severe jank and frame drops. 
- **Implementation**: The entire `PostCard` is wrapped in a `RepaintBoundary`. 
- **Verification**: By running the app in Profile mode and using Flutter DevTools (Performance view), we can verify that the GPU rasterization time stays low during rapid scrolling. The `RepaintBoundary` ensures that the shadow math is calculated only once when the card is built, and the GPU caches the rasterized result as a texture for subsequent frames.

### 2. RAM Protection (memCacheWidth)
Loading high-resolution images indiscriminately can quickly lead to Out-Of-Memory (OOM) crashes, especially in infinite feeds.
- **Implementation**: In the feed list, we strictly load the `media_thumb_url` using `CachedNetworkImage` with the `memCacheWidth` property set to `300`.
- **Verification**: By analyzing the Memory tab in Flutter DevTools, we can observe that the decoded image footprint precisely matches the specified cache width. Instead of allocating memory for a 4K image, the framework immediately downscales the image during decoding, keeping the RAM footprint incredibly small and completely avoiding OOM errors during infinite scrolling.

### 3. Tiered Loading & Hero Animations
- Tapping a post triggers a smooth `Hero` transition to a `DetailScreen`.
- To provide a premium user experience, the `DetailScreen` immediately displays the low-resolution thumbnail directly from the cache. 
- Meanwhile, it asynchronously fetches the higher-resolution `media_mobile_url` (with a max `memCacheWidth` of `1080`) and seamlessly cross-fades it in once loaded.

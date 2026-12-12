const DownloadStatus = {
  PENDING: 0,
  READY: 1,
  EXPIRED: 2,
  FAILED: 3
}

const SyncStatus = {
  UNSET: 0,
  SUCCESS: 1,
  FAILED: 2
}

const CoverDestination = {
  METADATA: 0,
  AUDIOBOOK: 1
}

const BookCoverAspectRatio = {
  STANDARD: 0,
  SQUARE: 1
}

const PlayMethod = {
  DIRECTPLAY: 0,
  DIRECTSTREAM: 1,
  TRANSCODE: 2,
  LOCAL: 3
}

const PlayerState = {
  IDLE: 0,
  BUFFERING: 1,
  READY: 2,
  ENDED: 3
}

// On-screen skip buttons in the player (components/app/AudioPlayer.vue).
// Every tunable for them lives here. Headset and notification jumps still use
// the "Jump backwards/forwards time" settings.
const SkipButtons = {
  SMALL_SECONDS: 10, // tap on the inner pair
  LARGE_SECONDS: 60, // tap on the outer pair
  LARGE_HOLD_SECONDS: 600, // long press on the outer pair
  LONG_PRESS_MS: 500 // how long a press must last to count as a long press
}

const Constants = {
  DownloadStatus,
  SyncStatus,
  CoverDestination,
  BookCoverAspectRatio,
  PlayMethod,
  PlayerState,
  SkipButtons
}

export {
  PlayMethod,
  PlayerState,
  BookCoverAspectRatio,
  SkipButtons
}

export default ({ app }, inject) => {
  inject('constants', Constants)
}
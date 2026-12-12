<template>
  <div class="jump-icon skip-button text-fg cursor-pointer flex flex-col items-center" @pointerdown="pointerDown" @pointerup="cancelHoldTimer" @pointercancel="cancelHoldTimer" @pointerleave="cancelHoldTimer" @contextmenu.prevent @click.stop="click">
    <span class="material-symbols text-3xl leading-none">{{ icon }}</span>
    <span v-if="showLabel" class="jump-label text-[10px] font-semibold leading-tight">{{ label }}</span>
  </div>
</template>

<script>
import { SkipButtons } from '@/plugins/constants'

// A player jump button. A tap emits "tap". With `hold` set, a press that lasts
// SkipButtons.LONG_PRESS_MS emits "hold" while the finger is still down, and the
// click that follows on release is swallowed, so a long press never also taps.
export default {
  props: {
    icon: String,
    label: String,
    showLabel: Boolean,
    hold: Boolean
  },
  data() {
    return {
      holdTimer: null,
      holdFired: false
    }
  },
  methods: {
    pointerDown() {
      // Reset on every new press: a long press cancelled by the system
      // (no click afterwards) must not swallow the next tap.
      this.holdFired = false
      this.cancelHoldTimer()
      if (!this.hold) return
      this.holdTimer = setTimeout(() => {
        this.holdTimer = null
        this.holdFired = true
        this.$emit('hold')
      }, SkipButtons.LONG_PRESS_MS)
    },
    cancelHoldTimer() {
      if (this.holdTimer) {
        clearTimeout(this.holdTimer)
        this.holdTimer = null
      }
    },
    click() {
      if (this.holdFired) {
        this.holdFired = false
        return
      }
      this.$emit('tap')
    }
  },
  beforeDestroy() {
    this.cancelHoldTimer()
  }
}
</script>

<style scoped>
.skip-button {
  -webkit-user-select: none;
  user-select: none;
  -webkit-touch-callout: none;
  touch-action: manipulation;
}
</style>

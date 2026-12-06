<template>
  <div class="book-card" @click="$emit('openBookDetail')">
    <div class="book-cover-frame">
      <img
        class="book-cover"
        :src="book.coverPath"
        @contextmenu="$emit('onBookContextMenu', $event, book)"
      />
      <el-tag class="book-card-language" size="small"
        :type="isChineseTranslatedManga(book) ? 'danger' : 'info'"
        effect="dark"
        @click.stop="$emit('handleSearchString', `:count=${book.readCount}`)"
      >{{book.readCount}}</el-tag>
      <el-icon
        :size="16"
        :color="book.mark ? '#f7b731' : 'rgba(232, 241, 255, 0.8)'"
        class="book-card-mark" @click.stop="switchMark(book)"
      ><BookmarkTwotone /></el-icon>
      <div class="book-cover-overlay">
        <div class="collect-tag" v-if="filterCollectTag(book.tags).length">
          <el-tag
            v-for="tag in filterCollectTag(book.tags)" :key="tag.id"
            @click.stop="$emit('searchFromTag', tag.tag, tag.cat)"
            class="book-collect-tag"
            :color="tag.color"
            size="small"
            effect="dark"
          >{{tag.letter}}:{{resolvedTranslation[tag.cat]?.[tag.tag]?.name || tag.tag}}</el-tag>
        </div>
      </div>
    </div>
    <div class="book-info">
      <p class="book-title"
        @contextmenu="onMangaTitleContextMenu($event, book)"
        :title="getDisplayTitle(book)"
      >{{getDisplayTitle(book)}}</p>
      <div class="book-meta-row">
        <span class="book-pagecount">
          <span v-if="book.pageDiff" class="diff-num">{{book.pageCount}} | </span>{{ book.pageDiff ? book.filecount + 'P' : book.pageCount + 'P' }}
        </span>
        <span
          class="book-status-chip"
          :class="'status-' + (book.status || 'non-tag')"
          @click.stop="$emit('searchFromTag', book.status)"
        >{{book.status === 'tagged' ? '已同步' : book.status === 'tag-failed' ? '未抓取' : '未同步'}}</span>
      </div>
    </div>
  </div>
</template>

<script setup>
import { useI18n } from 'vue-i18n'
import { BookmarkTwotone } from '@vicons/material'
import ContextMenu from '@imengyu/vue3-context-menu'

import { storeToRefs } from 'pinia'
import { useAppStore } from '../pinia.js'
const appStore = useAppStore()
const { setting, resolvedTranslation } = storeToRefs(appStore)
const { getDisplayTitle, isChineseTranslatedManga, switchMark } = appStore

const { t } = useI18n()

const emit = defineEmits([
  'openBookDetail',
  'onBookContextMenu',
  'handleSearchString',
  'searchFromTag',
])

defineProps({
  book: Object
})

const filterCollectTag = (tagObject) => {
  if (setting.value.showCollectTag) {
    const collectTag = setting.value.collectTag || []
    return collectTag.filter(tag => tagObject[tag.cat] && tagObject[tag.cat].includes(tag.tag))
  } else {
    return []
  }
}

const onMangaTitleContextMenu = (e, book) => {
  e.preventDefault()
  ContextMenu.showContextMenu({
    x: e.x,
    y: e.y,
    items: [
      {
        label: t('c.copyTitleToClipboard'),
        onClick: () => {
          ipcRenderer.invoke('copy-text-to-clipboard', book.title_jpn || book.title)
        }
      },
      {
        label: t('c.copyLinkToClipboard'),
        onClick: () => {
          ipcRenderer.invoke('copy-text-to-clipboard', book.url)
        }
      },
      {
        label: t('c.copyTitleAndLinkToClipboard'),
        onClick: () => {
          ipcRenderer.invoke('copy-text-to-clipboard', `${book.title_jpn || book.title}\n${book.url}\n`)
        }
      },
    ]
  })
}

</script>

<style lang="stylus">
.book-card
  display: inline-block
  box-sizing: border-box
  width: 220px
  margin: 6px
  overflow: hidden
  border: 1px solid var(--el-border-color-lighter)
  border-radius: 14px
  background: var(--el-bg-color-overlay)
  box-shadow: 0 8px 22px rgba(0, 0, 0, 0.14)
  position: relative
  text-align: left
  cursor: pointer
  transition: transform 0.2s ease, border-color 0.2s ease, box-shadow 0.2s ease
.book-card-frame:hover .book-card,
.book-card-frame:focus .book-card
  transform: translateY(-3px)
  border-color: rgba(59, 130, 246, 0.55)
  box-shadow: 0 18px 36px rgba(3, 10, 30, 0.25), 0 0 0 1px rgba(59, 130, 246, 0.35)
.book-cover-frame
  overflow: hidden
  background: var(--el-fill-color-light)
  position: relative
  cursor: pointer
.book-cover
  display: block
  width: 100%
  height: 300px
  object-fit: cover
  transition: transform 0.35s ease
.book-card-frame:hover .book-cover
  transform: scale(1.03)
.book-cover-overlay
  position: absolute
  bottom: 0
  left: 0
  right: 0
  padding: 12px 9px 6px
  background: linear-gradient(180deg, rgba(4, 8, 18, 0) 0%, rgba(4, 8, 18, 0.45) 60%, rgba(4, 8, 18, 0.72) 100%)
  pointer-events: none
.book-info
  padding: 9px 12px 10px
.book-title
  display: -webkit-box
  height: 34px
  margin: 0 0 6px
  overflow: hidden
  font-size: 13px
  font-weight: 600
  line-height: 17px
  color: var(--el-text-color-primary)
  cursor: pointer
  -webkit-box-orient: vertical
  -webkit-line-clamp: 2
.book-meta-row
  display: flex
  align-items: center
  justify-content: space-between
  font-size: 11px
  color: var(--el-text-color-secondary)
.book-pagecount
  line-height: 1
  .diff-num
    color: var(--el-color-danger)
.book-status-chip
  display: inline-flex
  align-items: center
  height: 18px
  padding: 0 7px
  border-radius: 999px
  font-size: 10.5px
  line-height: 18px
  font-weight: 600
  cursor: pointer
  transition: filter 0.15s
  &:hover
    filter: brightness(1.1)
  &.status-tagged
    background: rgba(64, 160, 120, 0.16)
    color: var(--el-color-success)
  &.status-tag-failed
    background: rgba(230, 162, 60, 0.18)
    color: var(--el-color-warning)
  &.status-non-tag
    background: rgba(100, 120, 160, 0.18)
    color: var(--el-text-color-secondary)
.book-card-mark
  position: absolute
  top: 8px
  right: 8px
  padding: 4px
  border-radius: 8px
  background: rgba(6, 12, 26, 0.5)
  backdrop-filter: blur(4px)
  cursor: pointer
.book-card-language
  position: absolute
  top: 8px
  left: 8px
  height: 20px
  padding: 0 7px
  border: none
  border-radius: 999px
  background: rgba(6, 12, 26, 0.6) !important
  color: #e7efff !important
  font-size: 11px
  line-height: 20px
  backdrop-filter: blur(4px)
  cursor: pointer
.book-card-language.el-tag--danger
  background: rgba(214, 69, 96, 0.85) !important
  color: #ffffff !important
.collect-tag
  margin: 0
  overflow: hidden
  white-space: nowrap
  pointer-events: auto
  .book-collect-tag
    height: 18px
    margin: 0 4px 0 0
    padding: 0 6px
    border-width: 0
    border-radius: 6px
    font-size: 10px
    line-height: 18px
    cursor: pointer
</style>

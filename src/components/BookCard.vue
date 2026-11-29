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
      <div class="book-cover-caption">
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
        <p class="book-title"
          @contextmenu="onMangaTitleContextMenu($event, book)"
          :title="getDisplayTitle(book)"
        >{{getDisplayTitle(book)}}</p>
        <div class="book-cover-meta">
          <el-tag class="book-card-pagecount" size="small" effect="dark"
            :type="book.pageDiff ? 'danger' : 'info'"
          >{{ book.pageDiff ? `${book.pageCount}|${book.filecount}P` : `${book.pageCount}P` }}</el-tag>
          <el-tag
            class="book-status-tag"
            size="small"
            effect="dark"
            :type="book.status === 'non-tag' ? 'info' : book.status === 'tagged' ? 'success' : 'warning'"
            @click.stop="$emit('searchFromTag', book.status)"
          >{{book.status}}</el-tag>
        </div>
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
  box-shadow: 0 8px 22px rgba(0, 0, 0, 0.18)
  position: relative
  text-align: left
  cursor: pointer
  transition: transform 0.2s ease, border-color 0.2s ease, box-shadow 0.2s ease
.book-card-frame:hover .book-card,
.book-card-frame:focus .book-card
  transform: translateY(-3px)
  border-color: rgba(59, 130, 246, 0.55)
  box-shadow: 0 18px 36px rgba(3, 10, 30, 0.5), 0 0 0 1px rgba(59, 130, 246, 0.35)
.book-cover-frame
  overflow: hidden
  background: var(--el-fill-color-light)
  position: relative
  cursor: pointer
.book-cover
  display: block
  width: 100%
  height: 330px
  object-fit: cover
  transition: transform 0.35s ease
.book-card-frame:hover .book-cover
  transform: scale(1.03)
.book-cover-caption
  position: absolute
  right: 0
  bottom: 0
  left: 0
  padding: 42px 9px 9px
  background: linear-gradient(180deg, rgba(4, 8, 18, 0) 0%, rgba(4, 8, 18, 0.55) 46%, rgba(4, 8, 18, 0.94) 100%)
  pointer-events: none
.book-title
  display: -webkit-box
  height: 34px
  margin: 0
  overflow: hidden
  font-size: 13px
  font-weight: 600
  line-height: 17px
  color: #f3f7ff
  text-shadow: 0 1px 6px rgba(0, 0, 0, 0.65)
  cursor: pointer
  pointer-events: auto
  -webkit-box-orient: vertical
  -webkit-line-clamp: 2
.book-cover-meta
  display: flex
  align-items: center
  justify-content: space-between
  margin-top: 5px
  pointer-events: auto
.book-card-pagecount, .book-status-tag
  height: 18px
  padding: 0 6px
  border-width: 0
  border-radius: 6px
  font-size: 10px
  line-height: 18px
.book-status-tag
  cursor: pointer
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
  margin: 0 0 5px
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

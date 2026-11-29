<template>
  <div class="book-card">
    <div class="book-cover-frame">
      <img
        class="book-cover"
        :src="book.coverPath"
        @click="$emit('handleClickCover')"
        @contextmenu="$emit('onBookContextMenu', $event, book)"
      />
      <el-tag class="book-card-language" size="small"
        :type="isChineseTranslatedManga(book) ? 'danger' : 'info'"
        effect="dark"
        @click="$emit('handleSearchString', `:count=${book.readCount}`)"
      >{{book.readCount}}</el-tag>
      <el-icon
        :size="16"
        :color="book.mark ? '#f7b731' : 'rgba(232, 241, 255, 0.8)'"
        class="book-card-mark" @click="switchMark(book)"
      ><BookmarkTwotone /></el-icon>
      <div class="book-cover-caption">
        <p class="book-title"
          @click="$emit('openBookDetail')"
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
            @click="$emit('searchFromTag', book.status)"
          >{{book.status}}</el-tag>
        </div>
      </div>
    </div>
    <div class="collect-tag">
      <el-tag
        v-for="tag in filterCollectTag(book.tags)" :key="tag.id"
        @click="$emit('searchFromTag', tag.tag, tag.cat)"
        class="book-collect-tag"
        :color="tag.color"
        size="small"
        effect="dark"
      >{{tag.letter}}:{{resolvedTranslation[tag.cat]?.[tag.tag]?.name || tag.tag}}</el-tag>
    </div>
    <div class="book-card-footer">
      <el-button-group class="outer-read-button-group">
        <el-button size="small" class="outer-read-button" plain @click="$emit('openLocalBook')">{{$t('m.re')}}</el-button>
        <el-button size="small" class="outer-read-button" plain @click="$emit('viewManga')">{{$t('m.ad')}}</el-button>
      </el-button-group>
      <el-rate v-model="bookRating" size="small" allow-half @change="saveBook(Object.assign({}, book, {rating: bookRating}))"/>
    </div>
  </div>
</template>

<script setup>
import { ref, watchEffect } from 'vue'
import { useI18n } from 'vue-i18n'
import { BookmarkTwotone } from '@vicons/material'
import ContextMenu from '@imengyu/vue3-context-menu'

import { storeToRefs } from 'pinia'
import { useAppStore } from '../pinia.js'
const appStore = useAppStore()
const { setting, resolvedTranslation } = storeToRefs(appStore)
const { getDisplayTitle, isChineseTranslatedManga, saveBook, switchMark } = appStore

const { t } = useI18n()

const emit = defineEmits([
  'openBookDetail',
  'handleClickCover',
  'onBookContextMenu',
  'handleSearchString',
  'searchFromTag',
  'openLocalBook',
  'viewManga',
])

const props = defineProps({
  book: Object
})

const bookRating = ref(props.book.rating)

watchEffect(() => {
  bookRating.value = props.book.rating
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
  min-height: 352px
  margin: 6px
  padding: 8px 8px 6px
  border: 1px solid var(--el-border-color-lighter)
  border-radius: 14px
  background: var(--el-bg-color-overlay)
  box-shadow: 0 8px 22px rgba(0, 0, 0, 0.18)
  position: relative
  text-align: left
  transition: transform 0.2s ease, border-color 0.2s ease, box-shadow 0.2s ease
.book-card-frame:hover .book-card,
.book-card-frame:focus .book-card
  transform: translateY(-3px)
  border-color: rgba(59, 130, 246, 0.55)
  box-shadow: 0 18px 36px rgba(3, 10, 30, 0.5), 0 0 0 1px rgba(59, 130, 246, 0.35)
.book-cover-frame
  overflow: hidden
  border-radius: 10px
  background: var(--el-fill-color-light)
  position: relative
  cursor: pointer
.book-cover
  display: block
  width: 100%
  height: 286px
  object-fit: cover
  transition: transform 0.35s ease
.book-card-frame:hover .book-cover
  transform: scale(1.03)
.book-cover-caption
  position: absolute
  right: 0
  bottom: 0
  left: 0
  padding: 30px 9px 8px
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
  margin: 6px 2px 0
  overflow: hidden
  .book-collect-tag
    height: 18px
    margin: 0 4px 4px 0
    padding: 0 6px
    border-width: 0
    border-radius: 6px
    font-size: 10px
    line-height: 18px
    cursor: pointer
.book-card-footer
  display: flex
  align-items: center
  justify-content: space-between
  gap: 6px
  margin-top: 2px
  padding: 0 2px
.outer-read-button-group
  .outer-read-button
    height: 22px
    padding: 0 9px
    border-radius: 7px
    border-color: rgba(59, 130, 246, 0.35)
    background: rgba(59, 130, 246, 0.08)
    color: var(--el-color-primary)
    font-size: 11px
  .outer-read-button:hover
    border-color: var(--el-color-primary)
    background: rgba(59, 130, 246, 0.2)
    color: var(--el-color-primary)
.book-card-footer .el-rate
  display: inline-flex
  height: 18px
</style>

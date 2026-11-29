<template>
  <div class="book-card book-card-collection">
    <div class="book-cover-frame">
      <img class="book-cover" :src="book.coverPath" @click="$emit('openCollection')"/>
      <el-tag effect="dark" type="warning" class="book-collection-tag">{{$t('m.collection')}}</el-tag>
      <el-tag class="book-card-language" size="small" effect="dark"
        :type="isChineseTranslatedManga(book) ? 'danger' : 'info'"
      >{{book.readCount}}</el-tag>
      <el-icon :size="16" :color="book.mark ? '#f7b731' : 'rgba(232, 241, 255, 0.8)'" class="book-card-mark"><BookmarkTwotone /></el-icon>
      <div class="book-cover-caption">
        <p class="book-title" :title="book.title">{{book.title}}</p>
        <div class="book-cover-meta">
          <el-tag class="book-card-pagecount" size="small" type="info" effect="dark">{{ book.chapterCount }}C</el-tag>
          <el-rate :model-value="book.rating" size="small" allow-half disabled/>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { BookmarkTwotone } from '@vicons/material'

import { useAppStore } from '../pinia.js'
const appStore = useAppStore()
const { isChineseTranslatedManga } = appStore

const emit = defineEmits(['openCollection'])

const props = defineProps({
  book: Object
})

</script>

<style lang="stylus">
.book-card-collection
  min-height: 0
  .book-cover-caption
    pointer-events: none
  .book-title
    pointer-events: none
  .book-cover-meta
    pointer-events: none
  .book-collection-tag
    position: absolute
    top: 8px
    right: 8px
    height: 20px
    padding: 0 8px
    border-width: 0
    border-radius: 999px
    font-size: 10px
    line-height: 20px
  .book-card-mark
    top: 36px
</style>

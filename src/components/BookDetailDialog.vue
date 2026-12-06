<template>
  <el-dialog v-model="dialogVisibleBookDetail"
    :modal="false"
    width="420px"
    class="dialog-detail"
  >
    <el-row :gutter="20" class="book-detail-card">
      <el-col :span="6" class="detail-side">
        <el-row class="book-detail-function book-detail-cover-frame">
          <img
            class="book-detail-cover"
            :src="bookDetail.coverPath"
            @click="$emit('openContentView', bookDetail)"
            @mousedown.middle.prevent="openLocalBook(bookDetail)"
            @contextmenu="$emit('openThumbnailView', bookDetail)"
          />
          <el-icon
            :size="30"
            :color="bookDetail.mark ? '#f7b731' : 'rgba(232, 241, 255, 0.8)'"
            class="book-detail-star" @click="switchMark(bookDetail)"
          ><BookmarkTwotone /></el-icon>
          <div class="next-manga-pane" @click="$emit('jumpMangeDetail', 1)"><el-icon text><CaretRight20Regular /></el-icon></div>
          <div class="prev-manga-pane" @click="$emit('jumpMangeDetail', -1)"><el-icon text><CaretLeft20Regular /></el-icon></div>
        </el-row>
        <p class="detail-title-text url-link"
          @click="openUrl(bookDetail.url)"
          @contextmenu="onMangaTitleContextMenu($event, bookDetail)"
          :title="getDisplayTitle(bookDetail)"
        >{{getDisplayTitle(bookDetail)}}</p>
        <el-row class="book-detail-function detail-meta">
          <el-descriptions :column="1">
            <el-descriptions-item :label="$t('m.pageCount')+':'" :class-name="bookDetail.pageDiff ? 'text-red' : ''">
              {{bookDetail.pageCount}} | {{bookDetail.filecount}}
            </el-descriptions-item>
            <el-descriptions-item :label="$t('m.fileSize')+':'">
              {{Math.floor(bookDetail.bundleSize / 1048576)}} | {{Math.floor(bookDetail.filesize / 1048576)}} MB
            </el-descriptions-item>
            <el-descriptions-item :label="$t('m.readCount')+':'">{{bookDetail.readCount}}</el-descriptions-item>
            <el-descriptions-item :label="$t('m.mtime')+':'">{{new Date(bookDetail.mtime).toLocaleString("zh-CN")}}</el-descriptions-item>
            <el-descriptions-item :label="$t('m.postTime')+':'">{{new Date(bookDetail.posted * 1000).toLocaleString("zh-CN")}}</el-descriptions-item>
          </el-descriptions>
        </el-row>
        <el-row class="book-detail-function">
          <el-button-group class="book-detail-read-group">
            <el-button plain @click="openLocalBook(bookDetail)">{{$t('m.re')}}</el-button>
            <el-button type="primary" @click="$emit('openContentView', bookDetail)">{{$t('m.ad')}}</el-button>
          </el-button-group>
        </el-row>
        <el-row class="book-detail-function">
          <el-button plain @click="triggerShowComment">{{setting.showComment ? $t('m.hideComment') : $t('m.showComment')}}</el-button>
          <el-button type="primary" plain @click="editTags">{{editingTag ? $t('m.showTag') : $t('m.editTag')}}</el-button>
        </el-row>
        <el-row class="book-detail-function">
          <el-button type="primary" plain
            @click="$emit('openSearchDialog')"
          >{{$t('m.getMetadata')}}</el-button>
          <el-button type="primary" plain @click="triggerHiddenBook(bookDetail)">{{bookDetail.hiddenBook ? $t('m.showManga') : $t('m.hideManga')}}</el-button>
        </el-row>
        <el-row class="book-detail-function">
          <el-button type="danger" plain @click="deleteLocalBook(bookDetail)">{{$t('m.deleteFile')}}</el-button>
          <el-button plain @click="rescanBook(bookDetail)">{{$t('m.rescan')}}</el-button>
          <el-button type="primary" plain @click="showFile(bookDetail.filepath)">{{$t('m.openMangaFileLocation')}}</el-button>
        </el-row>
      </el-col>
      <el-col :span="18" class="detail-main">
        <el-scrollbar class="book-tag-frame">
          <div v-if="editingTag">
            <div class="edit-line">
              <el-input v-model="bookDetail.title_jpn" :placeholder="$t('m.title')" @change="saveBook(bookDetail)"></el-input>
            </div>
            <div class="edit-line">
              <el-input v-model="bookDetail.title" :placeholder="$t('m.englishTitle')" @change="saveBook(bookDetail)"></el-input>
            </div>
            <div class="edit-line">
              <el-select v-model="bookDetail.status" :placeholder="$t('m.metadataStatus')" @change="saveBook(bookDetail)">
                <el-option v-for="status in statusOption" :value="status" :key="status" :label="status" />
              </el-select>
            </div>
            <div class="edit-line">
              <el-input v-model="bookDetail.url" :placeholder="$t('m.ehexAddress')" @change="saveBook(bookDetail)"></el-input>
            </div>
            <div class="edit-line">
              <el-select v-model="bookDetail.category" :placeholder="$t('m.category')" @change="saveBook(bookDetail)" clearable>
                <el-option v-for="cat in categoryOption" :value="cat" :key="cat" :label="cat" />
              </el-select>
            </div>
            <div class="edit-line" v-for="(arr, key) in tagGroup" :key="key">
              <el-select-v2
                v-model="bookDetail.tags[key]" :placeholder="key" @change="saveBookTags(bookDetail)"
                filterable clearable allow-create multiple :reserve-keyword="false" :height="340"
                :options="arr"
              >
              </el-select-v2>
            </div>
            <el-space wrap class="tag-edit-buttons">
              <el-button @click="addTagCat">{{$t('m.addCategory')}}</el-button>
              <el-button @click="$emit('getBookInfo')">{{$t('m.getTagbyUrl')}}</el-button>
              <el-button @click="resetMetadata(bookDetail)">{{$t('m.resetMetadata')}}</el-button>
              <el-button @click="copyTagClipboard(bookDetail)">{{$t('m.copyTagClipboard')}}</el-button>
              <el-button @click="pasteTagClipboard(bookDetail)">{{$t('m.pasteTagClipboard')}}</el-button>
            </el-space>
          </div>
          <div v-else class="detail-info">
            <el-descriptions :column="1" direction="vertical">
              <el-descriptions-item :label="$t('m.title')+':'">{{bookDetail.title_jpn}}</el-descriptions-item>
              <el-descriptions-item :label="$t('m.englishTitle')+':'">{{bookDetail.title}}</el-descriptions-item>
              <el-descriptions-item :label="$t('m.filename')+':'">{{returnFileNameWithExt(bookDetail.filepath)}}</el-descriptions-item>
              <el-descriptions-item :label="$t('m.fileLocation')+':'">{{returnDirname(bookDetail.filepath)}}</el-descriptions-item>
              <el-descriptions-item :label="$t('m.category')+':'">
                <el-tag v-if="bookDetail.category" type="info" class="book-tag" @click="$emit('searchFromTag', `cat:${bookDetail.category}`)">{{bookDetail.category}}</el-tag>
                <div v-if="bookDetail.tags && bookDetail.tags.misc && bookDetail.tags.misc.length" class="detail-misc-tags">
                  <el-popover
                    effect="dark"
                    trigger="hover"
                    :content="resolvedTranslation.misc?.[tag]?.intro || tag"
                    :disabled="!resolvedTranslation.misc?.[tag]?.intro"
                    placement="top-start"
                    :show-after="500"
                    width="300px"
                    v-for="tag in bookDetail.tags.misc" :key="tag"
                  >
                    <template #reference>
                      <el-tag
                        type="info"
                        class="book-tag"
                        @click="$emit('searchFromTag', tag, 'misc')"
                      >{{resolvedTranslation.misc?.[tag]?.name || tag }}</el-tag>
                    </template>
                  </el-popover>
                </div>
              </el-descriptions-item>
              <el-descriptions-item v-for="(tagArr, key) in detailTagGroups" :label="resolvedTranslation[key]?._name || key + ':'" :key="key">
                <el-popover
                  effect="dark"
                  trigger="hover"
                  :content="resolvedTranslation[key]?.[tag]?.intro || tag"
                  :disabled="!resolvedTranslation[key]?.[tag]?.intro"
                  placement="top-start"
                  :show-after="500"
                  width="300px"
                  v-for="tag in tagArr" :key="tag"
                >
                  <template #reference>
                    <el-tag
                      type="info"
                      class="book-tag"
                      @click="$emit('searchFromTag', tag, key)"
                    >{{resolvedTranslation[key]?.[tag]?.name || tag }}</el-tag>
                  </template>
                </el-popover>
              </el-descriptions-item>
            </el-descriptions>
          </div>
          <div v-if="setting.showComment" class="detail-comments">
            <p class="detail-section-title">{{$t('m.comment')}}</p>
            <div class="book-comment" v-for="comment in comments" :key="comment.id">
              <div class="book-comment-postby">{{comment.author}}<span class="book-comment-score">{{comment.score}}</span></div>
              <p class="book-comment-content" @contextmenu="onMangaCommentContextMenu($event, comment)">{{comment.content}}</p>
            </div>
          </div>
        </el-scrollbar>
      </el-col>
    </el-row>
  </el-dialog>
</template>

<script setup>
import { ref, watch, computed } from 'vue'
import { useI18n } from 'vue-i18n'
import { ElMessageBox } from 'element-plus'
import { CaretRight20Regular, CaretLeft20Regular } from '@vicons/fluent'
import { BookmarkTwotone } from '@vicons/material'
import { nanoid } from 'nanoid'
import he from 'he'
import * as linkify from 'linkifyjs'
import ContextMenu from '@imengyu/vue3-context-menu'
import { storeToRefs } from 'pinia'
import { useAppStore } from '../pinia.js'
import  { insertLocalReadRecord } from '../utils.js'

const appStore = useAppStore()
const {
  setting, bookDetail, resolvedTranslation,
  bookList, displayBookList, collectionList, openCollectionBookList,
  statusOption, categoryOption,
  pathSep,
} = storeToRefs(appStore)
const {
  printMessage,
  saveBook,
  returnFileNameWithExt,
  getDisplayTitle,
  resetMetadata,
  switchMark,
  copyTagClipboard,
  pasteTagClipboard,
} = appStore

const { t } = useI18n()

const emit = defineEmits([
  'openContentView',
  'openThumbnailView',
  'saveCollection',
  'handleRemoveBookDisplay',
  'openSearchDialog',
  'getBookInfo',
  'searchFromTag',
  'jumpMangeDetail',
  'addToHistory',
  'detailVisible',
])

const dialogVisibleBookDetail = ref(false)
watch(dialogVisibleBookDetail, (visible) => {
  emit('detailVisible', visible)
})

const openBookDetail = (book, addToHistory = true) => {
  bookDetail.value = book
  dialogVisibleBookDetail.value = true
  comments.value = []
  if (setting.value.showComment) getComments(book.url)
  if (addToHistory) emit('addToHistory', book.id)
}
const openUrl = (url) => {
  ipcRenderer.invoke('open-url', url)
}
const triggerHiddenBook = async (book) => {
  book.hiddenBook = !book.hiddenBook
  await saveBook(book)
}


const returnDirname = (filepath) => {
  return filepath.split(/[/\\]/).slice(0, -1).join(pathSep.value)
}

const showFile = (filepath) => {
  ipcRenderer.invoke('show-file', filepath)
}
const openLocalBook = (book) => {
  bookDetail.value = book
  if (setting.value.imageExplorer) {
    bookDetail.value.readCount += 1
    saveBook(bookDetail.value)
    ipcRenderer.invoke('open-local-book', bookDetail.value.filepath)
  } else {
    emit('openContentView', book)
  }
  insertLocalReadRecord(book.id)
}
const rescanBook = async (book) => {
  const bookInfo = await ipcRenderer.invoke('patch-local-metadata-by-book', _.cloneDeep(book))
  _.assign(book, bookInfo)
  await saveBook(book)
  printMessage('success', t('c.rescanSuccess'))
}
const deleteBook = async (book) => {
  await ipcRenderer.invoke('delete-local-book', book.filepath)
  .finally(() => {
    dialogVisibleBookDetail.value = false
    if (book.collectionHide) {
      _.forEach(collectionList.value, (collection) => {
        collection.list = _.filter(collection.list, hash_id => hash_id !== book.id && hash_id !== book.hash)
      })
      openCollectionBookList.value = _.filter(openCollectionBookList.value, bookOfCollection => {
        return bookOfCollection.id !== book.id && bookOfCollection.id !== book.hash
      })
      emit('saveCollection')
    } else {
      const findBookInBookList = _.findIndex(bookList.value, b => b.filepath === book.filepath)
      bookList.value.splice(findBookInBookList, 1)
      displayBookList.value = _.filter(displayBookList.value, b => b.filepath !== book.filepath)
      emit('handleRemoveBookDisplay')
    }
  })
}
const deleteLocalBook = (book) => {
  if (setting.value.skipDeleteConfirm) {
    deleteBook(book)
  } else {
    ElMessageBox.confirm(
      t('c.confirmDelete'),
      '',
      {}
    )
    .then(() => deleteBook(book))
  }
}

const comments = ref([])
const detailTagGroups = computed(() => _.omit(bookDetail.value.tags || {}, ['misc']))
const triggerShowComment = () => {
  if (setting.value.showComment) {
    setting.value.showComment = false
  } else {
    comments.value = []
    getComments(bookDetail.value.url)
    setting.value.showComment = true
  }
}
const getComments = (url) => {
  if (bookDetail.value.comments && bookDetail.value.comments.length) {
    comments.value = bookDetail.value.comments
    return
  }
  if (url && !/e-hentai|exhentai/.test(url)) {
    comments.value = []
    return
  }
  if (url) {
    ipcRenderer.invoke('get-ex-webpage', {
      url,
      cookie: appStore.cookie
    })
    .then(res => {
      comments.value = []
      const commentElements = new DOMParser().parseFromString(res, 'text/html').querySelectorAll('#cdiv>.c1')
      commentElements.forEach(e => {
        const author = e.querySelector('.c2 .c3').textContent
        const scoreTail = e.querySelectorAll('.c2 .nosel')
        const score = scoreTail[scoreTail.length - 1].textContent
        let content = e.querySelector('.c6').innerHTML
        const foundLink = _.uniqBy(linkify.find(content.replace(/[<"]/gi, ' '), 'url'), 'href')
        content = content.replace(/<br>/gi, '\n')
        content = content.replace(/<.+?>/gi, '')
        content = he.decode(content)
        comments.value.push({
          author, score, content, id: nanoid(), foundLink
        })
      })
    })
    .catch(err => {
      comments.value = []
      console.log(err)
    })
  } else {
    comments.value = []
  }
}

const editingTag = ref(false)
const tagGroup = ref({})
const editTags = () => {
  editingTag.value = !editingTag.value
  if (editingTag.value) {
    if (!_.has(bookDetail.value, 'tags')) bookDetail.value.tags = {}
    const tempTagGroup = {}
    _.forEach(bookList.value.map(b => b.tags), (tagObject) => {
      _.forIn(tagObject, (tagArray, tagCat) => {
        if (_.isArray(tagArray)) {
          if (_.has(tempTagGroup, tagCat)) {
            tagArray.forEach(tag => tempTagGroup[tagCat].add(tag))
          } else {
            tempTagGroup[tagCat] = new Set(tagArray)
          }
        }
      })
    })
    const showTranslation = setting.value.showTranslation
    _.forIn(tempTagGroup, (tagSet, tagCat) => {
      tempTagGroup[tagCat] = [...tagSet].sort().map(tag => ({
        value: tag,
        label: `${showTranslation ? (resolvedTranslation.value[tagCat]?.[tag]?.name || tag ) + ' || ' : ''}${tag}`
      }))
    })
    tagGroup.value = tempTagGroup
  } else {
    saveBookTags(bookDetail.value)
  }
}
const saveBookTags = (book) => {
  const compactTags = {}
  _.forIn(book.tags, (tagarr, tagCat) => {
    if (!_.isEmpty(tagarr)) {
      compactTags[tagCat] = tagarr
    }
  })
  const tagSortKey = ['language', 'parody', 'character', 'group', 'artist', 'male', 'female', 'mixed', 'other', 'cosplayer']
  const sortedTags = {}
  tagSortKey.forEach(tagCat => {
    if (compactTags[tagCat]) {
      sortedTags[tagCat] = compactTags[tagCat]
    }
  })
  book.tags = Object.assign(sortedTags, compactTags)
  saveBook(book)
}
const addTagCat = () => {
  ElMessageBox.prompt(t('c.inputCategoryName'), t('m.addCategory'), {
    inputPattern: /^[\p{L}\d_]+$/u,
    inputErrorMessage: t('c.categoryNameError')
  })
  .then(({ value }) => {
    tagGroup.value[value] = []
  })
  .catch(() => {
    printMessage('info', t('c.canceled'))
  })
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

const onMangaCommentContextMenu = (e, comment) => {
  e.preventDefault()
  const foundLink = comment.foundLink
  if (!_.isEmpty(foundLink)) {
    const items = foundLink.map(l => ({
      label: `${t('c.redirect')} ${l.href}`,
      onClick: () => {
        ipcRenderer.invoke('open-url', l.href)
      }
    }))
    ContextMenu.showContextMenu({
      x: e.x,
      y: e.y,
      items
    })
  }
}

defineExpose({
  dialogVisibleBookDetail,
  editingTag,
  openBookDetail,
  openLocalBook,
  rescanBook,
  getComments,
  showFile,
  deleteLocalBook,
  triggerHiddenBook,
})

</script>

<style lang="stylus">
.el-dialog.is-fullscreen.dialog-detail
  .el-dialog__header
    .el-dialog__headerbtn
      margin: 8px 16px 0 0
      .el-icon
        width: 32px
        svg
          height: 32px
          width: 32px

.text-red
  color: red !important

.detail-book-title
  height: 44px
  overflow-y: hidden
  margin: 0 24px
.url-link
  cursor: pointer
.book-detail-card
  .detail-side
    display: flex
    flex-direction: column
    max-height: calc(100vh - 140px)
    overflow-y: auto
    padding-right: 8px
  .detail-title-text
    margin: 2px 4px 12px
    font-size: 15px
    font-weight: 600
    line-height: 1.45
    color: var(--el-text-color-primary)
    word-break: break-word
    white-space: normal
    text-align: left
    cursor: pointer
  .book-detail-function, .book-detail-rate
    justify-content: center
    margin-bottom: 10px
  .book-detail-function
    display: flex
    flex-wrap: wrap
    gap: 8px
    .el-button
      flex: 1 1 auto
      margin: 0
  .detail-meta
    padding: 14px 16px
    border: 1px solid rgba(59, 130, 246, 0.16)
    border-radius: 14px
    background: rgba(13, 24, 46, 0.6)
    .el-descriptions
      width: 100%
    .el-descriptions__label
      width: 88px
  .book-detail-cover-frame
    position: relative
    width: 100%
    max-width: 300px
    margin: 0 auto 12px
    .book-detail-cover
      display: block
      width: 100%
      height: auto
      aspect-ratio: 0.707
      object-fit: cover
      border-radius: 14px
    .next-manga-pane, .prev-manga-pane
      position: absolute
      bottom: 50%
      margin-bottom: -40px
      cursor: pointer
      opacity: 0
      transition-delay: 0.5s
      background-color: rgba(0, 0, 0, 0.3)
      .el-icon
        font-size: 30px
        margin: 26px 0
        color: #FFFFFF
    .next-manga-pane
      right: 0
      border-radius: 4px 0 0 4px
    .prev-manga-pane
      left: 0
      border-radius: 0 4px 4px 0
    .next-manga-pane:hover, .prev-manga-pane:hover
      opacity: 1
      transition-delay: 0s
    .book-detail-star
      position: absolute
      cursor: pointer
      right: 4px
      top: 4px
  .edit-line
    margin: 4px 0
    .el-select, .el-select-v2
      width: 100%
  .el-descriptions__label
    display: inline-block
    text-align: right
    width: 80px
.book-tag-edit-popover
  .el-descriptions__cell
    padding-bottom: 0 !important
  .el-descriptions__label
    display: inline-block
    text-align: right
    width: 65px
.book-tag-frame
  height: calc(100vh - 140px)
  padding-right: 10px
  border: 1px solid rgba(59, 130, 246, 0.14)
  border-radius: 16px
  background: rgba(12, 22, 42, 0.72)
  box-sizing: border-box
  text-align: left
  .el-scrollbar__view
    padding: 20px 24px
.book-tag
  margin: 4px 6px
  cursor: pointer
.tag-edit-buttons
  margin-top: 4px
.detail-section-title
  margin: 22px 0 6px
  padding-top: 16px
  border-top: 1px solid rgba(255, 255, 255, 0.08)
  font-size: 15px
  font-weight: 700
  color: var(--el-text-color-primary)
.book-comment
  padding: 10px 0
  border-bottom: 1px solid rgba(255, 255, 255, 0.06)
  &:last-child
    border-bottom: none
  .book-comment-postby
    display: flex
    justify-content: space-between
    gap: 10px
    padding: 0
    background: transparent
    font-size: 12px
    color: var(--el-text-color-secondary)
  .book-comment-score
    flex: none
    margin: 0
    color: var(--el-color-primary)
  .book-comment-content
    margin: 6px 0 0
    padding: 0
    font-size: 13px
    line-height: 1.7
    white-space: pre-wrap
    color: var(--el-text-color-regular)

// ---------- detail panel ----------
.dialog-detail.el-dialog
  background: linear-gradient(180deg, #0a1326 0%, #070d1b 100%)
  .el-dialog__header
    padding: 18px 40px 6px
  .el-dialog__body
    max-width: 1520px
    margin: 0 auto
    padding: 6px 40px 24px
.detail-book-title
  height: auto
  margin: 0
  text-align: left
  font-size: 22px
  font-weight: 700
  letter-spacing: 0.01em
  color: var(--el-text-color-primary)
.book-detail-card
  .book-detail-cover-frame
    .book-detail-cover
      border-radius: 14px
      box-shadow: 0 18px 44px rgba(0, 0, 0, 0.45)
    .book-detail-star
      right: 4px
      top: 4px
      padding: 5px
      border-radius: 9px
      background: rgba(6, 12, 26, 0.5)
      backdrop-filter: blur(4px)
  .book-detail-rate
    margin-top: 8px
  .el-descriptions__label
    color: var(--el-text-color-secondary)
  .el-descriptions__content
    color: var(--el-text-color-primary)
  .book-tag
    height: 22px
    margin: 3px 6px 3px 0
    padding: 0 8px
    border: 1px solid var(--el-border-color-light)
    border-radius: 7px
    background: var(--el-fill-color-light)
    color: var(--el-text-color-regular)
    font-size: 12px
  .book-tag:hover
    border-color: var(--el-color-primary)
    color: var(--el-color-primary)
.book-detail-read-group
  display: flex
  width: 100%
  margin-bottom: 8px
  .el-button
    flex: 1

.detail-info
  .detail-misc-tags
    display: flex
    flex-wrap: wrap
    gap: 4px
    margin-top: 8px
  .el-descriptions__body
    background: transparent
    table
      background: transparent
  .el-descriptions__row
    border-bottom: 1px solid rgba(255, 255, 255, 0.05)
  .el-descriptions__label
    display: block
    width: auto !important
    margin: 10px 0 2px
    padding-bottom: 0 !important
    text-align: left
    font-size: 12px
    color: var(--el-text-color-secondary)
  .el-descriptions__content
    display: block
    padding-bottom: 8px
    font-size: 13px
    line-height: 1.6
    color: var(--el-text-color-primary)
    word-break: break-word
  .el-descriptions__cell
    padding-bottom: 0 !important
  .book-tag
    margin: 4px 6px 0 0

// ---------- docked right panel ----------
.dialog-detail.el-dialog
  position: fixed
  top: 0
  right: 0
  margin: 0
  width: 420px
  height: 100vh
  overflow: hidden
  border-left: 1px solid rgba(59, 130, 246, 0.22)
  border-radius: 0
  background: linear-gradient(180deg, #0a1326 0%, #070d1b 100%)
  box-shadow: -20px 0 50px rgba(0, 0, 0, 0.5)
  .el-dialog__header
    height: 40px
    padding: 6px 12px 0
  .el-dialog__body
    max-width: none
    height: calc(100vh - 40px)
    margin: 0
    padding: 10px 16px 24px
    overflow-y: auto
  .book-detail-card
    min-height: auto
  .detail-side
    max-height: none
    overflow: visible
    padding-right: 0
  .book-tag-frame
    height: auto
    .el-scrollbar__wrap
      overflow: visible
    .el-scrollbar__view
      padding: 16px
  .detail-side, .detail-main
    flex: 0 0 100% !important
    width: 100% !important
    max-width: 100% !important

// ---------- light theme ----------
html.light
  .book-detail-card
    .detail-meta
      border-color: var(--el-border-color-light)
      background: rgba(255, 255, 255, 0.85)
    .book-detail-cover
      box-shadow: 0 18px 40px rgba(28, 45, 80, 0.20)
  .book-tag-frame
    border-color: var(--el-border-color-light)
    background: rgba(255, 255, 255, 0.75)
  .detail-section-title
    border-top-color: var(--el-border-color-lighter)
  .book-comment
    border-bottom-color: var(--el-border-color-extra-light)
  .detail-info
    .el-descriptions__row
      border-bottom-color: var(--el-border-color-extra-light)
</style>
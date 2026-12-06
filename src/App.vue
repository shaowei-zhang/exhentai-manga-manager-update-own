<template>
  <el-config-provider :locale="localeFile">
    <div id="progressbar" :style="{ width: progress + '%' }"></div>
    <div class="app-shell">
      <aside class="app-sidebar">
        <div class="app-brand">
          <img class="app-brand-logo" src="./assets/logo.png" alt="" />
          <div class="app-brand-text">
            <span class="app-brand-title">{{ $t('m.appTitle') }}</span>
            <span class="app-brand-sub">{{ $t('m.appSubtitle') }}</span>
          </div>
        </div>
        <nav class="sidebar-nav">
          <button class="sidebar-item" @click="$refs.FolderTreeRef.openFolderTree()">
            <el-icon><component :is="TreeViewAlt" /></el-icon><span>{{ $t('m.folderTree') }}</span>
          </button>
          <button class="sidebar-item" @click="shuffleBook">
            <el-icon><component :is="MdShuffle" /></el-icon><span>{{ $t('m.shuffle') }}</span>
          </button>
          <button class="sidebar-item" :disabled="buttonLoadBookListLoading" @click="loadBookList(true)">
            <el-icon><component :is="MdRefresh" /></el-icon><span>{{ $t('m.manualScan') }}</span>
          </button>
          <button class="sidebar-item" :class="{ 'is-active': metadataMenuOpen }" @click="metadataMenuOpen = !metadataMenuOpen">
            <el-icon><component :is="MdCodeDownload" /></el-icon><span>{{ $t('m.batchGetMetadata') }}</span>
          </button>
          <div v-if="metadataMenuOpen" class="sidebar-subgroup">
            <button class="sidebar-item sidebar-subitem" :disabled="buttonGetMetadatasLoading" @click="getBookListMetadata()">
              <el-icon><component :is="MdCodeDownload" /></el-icon><span>{{ $t('m.ehentaiMetadata') }}</span>
            </button>
            <button class="sidebar-item sidebar-subitem" :disabled="buttonGetMetadatasLoading" @click="getBookListMetadataWnacg()">
              <el-icon><component :is="TagGroup" /></el-icon><span>{{ $t('m.wnacgMetadata') }}</span>
            </button>
          </div>
          <button class="sidebar-item" @click="$refs.TagGraphRef.displayTagGraph()">
            <el-icon><component :is="ArrowTrendingLines20Filled" /></el-icon><span>{{ $t('m.tagAnalysis') }}</span>
          </button>
          <button class="sidebar-item" v-if="!editTagView" :class="{ 'is-active': editCollectionView }"
            @click="!editCollectionView && $refs.EditViewRef.enterEditCollectionView()">
            <el-icon><component :is="CicsSystemGroup" /></el-icon><span>{{ $t('m.manageCollection') }}</span>
          </button>
          <div v-if="editCollectionView" class="sidebar-subgroup">
            <button class="sidebar-item sidebar-subitem" @click="$refs.EditViewRef.addCollection()">
              <el-icon><component :is="Collections24Regular" /></el-icon><span>{{ $t('m.addCollection') }}</span>
            </button>
            <button class="sidebar-item sidebar-subitem" @click="$refs.EditViewRef.editCollection()">
              <el-icon><component :is="Edit" /></el-icon><span>{{ $t('m.editCollection') }}</span>
            </button>
            <button class="sidebar-item sidebar-subitem" @click="$refs.EditViewRef.saveCollection()">
              <el-icon><component :is="Save16Regular" /></el-icon><span>{{ $t('m.save') }}</span>
            </button>
            <button class="sidebar-item sidebar-subitem" @click="$refs.EditViewRef.exitCollectionView()">
              <el-icon><component :is="MdExit" /></el-icon><span>{{ $t('m.exit') }}</span>
            </button>
          </div>
          <button class="sidebar-item" v-if="!editCollectionView" :class="{ 'is-active': editTagView }"
            @click="!editTagView && $refs.EditViewRef.enterEditTagView()">
            <el-icon><component :is="TagGroup" /></el-icon><span>{{ $t('m.manageTag') }}</span>
          </button>
          <div v-if="editTagView" class="sidebar-subgroup">
            <button class="sidebar-item sidebar-subitem" @click="$refs.EditViewRef.exitEditTagView()">
              <el-icon><component :is="MdExit" /></el-icon><span>{{ $t('m.exit') }}</span>
            </button>
          </div>
        </nav>
        <div class="sidebar-spacer"></div>
        <button class="sidebar-item" @click="$refs.SettingRef.dialogVisibleSetting = true">
          <el-icon><component :is="SettingIcon" /></el-icon><span>{{ $t('m.setting') }}</span>
        </button>
        <button class="sidebar-item" @click="switchFullscreen">
          <el-icon><component :is="FullScreen" /></el-icon><span>{{ $t('m.fullscreen') }}</span>
        </button>
      </aside>
      <main class="app-main" :class="{ 'detail-open': detailOpen }">
        <div class="content-topbar">
          <el-autocomplete
            :model-value="searchString"
            :fetch-suggestions="querySearch"
            @keyup.enter="searchBook"
            @change="handleSearchStringChange"
            @input="handleInput"
            clearable
            :trigger-on-focus="false"
            class="search-input"
          >
            <template #default="{ item }">
              <span class="autocomplete-label">{{ item.label }}</span>
              <span class="autocomplete-value">{{ item.value }}</span>
            </template>
          </el-autocomplete>
          <el-button class="header-tool" type="primary" :icon="Search32Filled" @click="searchBook" :title="$t('m.search')"></el-button>
          <el-select class="sort-select" :placeholder="$t('m.sort_filter')" @change="handleSortChange" clearable v-model="sortValue">
            <el-option-group :label="$t('m.filter')">
              <el-option :label="$t('m.all')" value=""></el-option>
              <el-option :label="$t('m.bookmarkOnly')" value="mark"></el-option>
              <el-option :label="$t('m.collectionOnly')" value="collection"></el-option>
              <el-option :label="$t('m.hiddenOnly')" value="hidden"></el-option>
              <el-option :label="$t('m.recentReadOnly')" value="recentRead"></el-option>
            </el-option-group>
            <el-option-group :label="$t('m.sort')">
              <el-option :label="$t('m.shuffle')" value="shuffle"></el-option>
              <el-option :label="$t('m.addTimeAscend')" value="addAscend"></el-option>
              <el-option :label="$t('m.addTimeDescend')" value="addDescend"></el-option>
              <el-option :label="$t('m.mtimeAscend')" value="mtimeAscend"></el-option>
              <el-option :label="$t('m.mtimeDescend')" value="mtimeDescend"></el-option>
              <el-option :label="$t('m.postTimeAscend')" value="postAscend"></el-option>
              <el-option :label="$t('m.postTimeDescend')" value="postDescend"></el-option>
              <el-option :label="$t('m.ratingAscend')" value="scoreAscend"></el-option>
              <el-option :label="$t('m.ratingDescend')" value="scoreDescend"></el-option>
              <el-option :label="$t('m.readCountAscend')" value="readCountAscend"></el-option>
              <el-option :label="$t('m.readCountDescend')" value="readCountDescend"></el-option>
              <el-option :label="$t('m.artistAscend')" value="artistAscend"></el-option>
              <el-option :label="$t('m.artistDescend')" value="artistDescend"></el-option>
              <el-option :label="$t('m.titleAscend')" value="titleAscend"></el-option>
              <el-option :label="$t('m.titleDescend')" value="titleDescend"></el-option>
              <el-option :label="$t('m.pageAscend')" value="pageAscend"></el-option>
              <el-option :label="$t('m.pageDescend')" value="pageDescend"></el-option>
            </el-option-group>
          </el-select>
          <div class="scope-switch" role="group" :title="$t('m.wnacgScopeHint')">
            <button
              v-for="opt in wnacgScopeOptions"
              :key="opt.value"
              class="scope-switch-btn"
              :class="{ 'is-active': wnacgScope === opt.value }"
              @click="wnacgScope = opt.value"
            >
              <span class="scope-label">{{ opt.label }}</span>
              <span class="scope-count">{{ opt.count }}</span>
            </button>
          </div>
        </div>
    <RandomTags
      ref="randomTagsRef"
      v-if="!editTagView && !editCollectionView && !setting.disableRandomTag"
      @search="handleSearchString"
    />
    <el-row :gutter="20" class="book-card-area">
      <el-col :span="24" v-if="!editTagView && !editCollectionView" class="book-card-list" :style="{height: setting.disableRandomTag ? 'calc(100vh - 100px)' : 'calc(100vh - 148px)'}">
        <div
          v-for="(book, index) in visibleChunkDisplayBookList"
          :key="book.id"
          class="book-card-frame"
          v-lazy:[book.id]="{'enter': loadBookCardContent, 'leave': unloadBookCardContent}"
          :tabindex="index + 1"
        >
          <transition name="pop">
            <!-- show book card when book isn't a collection, book isn't hidden because collected,
              and book isn't hidden by user except sorting by onlyHiddenBook
              and book isn't hidden by folder select -->
            <BookCard
              :book="book"
              v-if="!book.isCollection && !book.collectionHide && (sortValue === 'hidden' || !book.hiddenBook) && !book.folderHide && visibilityMap[book.id]"
              @open-book-detail="$refs.BookDetailDialogRef.openBookDetail(book)"
              @handle-click-cover="handleClickCover(book)"
              @on-book-context-menu="onBookContextMenu"
              @handle-search-string="handleSearchString"
              @search-from-tag="searchFromTag"
              @open-local-book="$refs.BookDetailDialogRef.openLocalBook(book)"
              @view-manga="$refs.InternalViewerRef.viewManga(book)"
            />
            <BookCardCollection
              :book="book"
              v-else-if="book.isCollection && !book.folderHide && visibilityMap[book.id]"
              @open-collection="openCollection(book)"
            />
          </transition>
        </div>
      </el-col>
      <EditView
        ref="EditViewRef"
        @preview-manga="previewManga"
        @search-from-tag="searchFromTag"
        @load-book-list="loadBookList"
        @get-books-metadata="(bookList, gap, callback) => $refs.SearchDialogRef.getBooksMetadata(bookList, gap, callback)"
        @handle-remove-book-display="handleRemoveBookDisplay"
      />
    </el-row>
    <el-row class="pagination-bar">
      <el-pagination
        v-model:currentPage="currentPage"
        v-model:page-size="setting.pageSize"
        :page-sizes="[12, 24, 42, 72, 500, 5000, 1000000]"
        size="small"
        layout="total, sizes, prev, pager, next, jumper"
        :total="displayBookCount"
        @size-change="handleSizeChange"
        @current-change="handleCurrentPageChange"
        background
      />
    </el-row>
      </main>
    </div>
    <el-drawer v-model="drawerVisibleCollection"
      direction="btt"
      size="calc(100vh - 60px)"
      destroy-on-close
      class="collection-drawer"
    >
      <template #header>
        <div>
          <span class="open-collection-title">{{openCollectionTitle}}</span>
          <el-button type="primary" :icon="Edit" plain link class="collection-edit-button" @click="editCurrentCollection"/>
        </div>
      </template>
      <div class="collection-book-card-list">
        <div
          v-for="(book, index) in openCollectionBookList"
          :key="book.id"
          class="book-card-frame"
        >
          <BookCard
            :book="book"
            :tabindex="index + 1"
            @open-book-detail="$refs.BookDetailDialogRef.openBookDetail(book)"
            @handle-click-cover="handleClickCover(book)"
            @on-book-context-menu="onBookContextMenu"
            @handle-search-string="handleSearchString"
            @search-from-tag="searchFromTag"
            @open-local-book="$refs.BookDetailDialogRef.openLocalBook(book)"
            @view-manga="$refs.InternalViewerRef.viewManga(book)"
          />
        </div>
      </div>
    </el-drawer>
    <el-dialog v-model="moveFileDialogVisible" :title="$t('m.moveFile')" width="400px">
      <el-cascader
        v-model="moveFileTargetFolder"
        :options="folderTreeData"
        :props="{ checkStrictly: true }"
        filterable
        clearable
        style="width: 100%"
        :filter-method="filterFolderMethod"
        popper-class="book-tag-edit-cascader-popper"
      />
      <template #footer>
        <el-button @click="moveFileDialogVisible = false">{{$t('c.cancel')}}</el-button>
        <el-button type="primary" @click="confirmMoveFile">{{$t('m.move')}}</el-button>
      </template>
    </el-dialog>
    <BookDetailDialog
      ref="BookDetailDialogRef"
      @detail-visible="detailOpen = $event"
      @open-content-view="openContentView"
      @open-thumbnail-view="openThumbnailView"
      @save-collection="$refs.EditViewRef.saveCollection()"
      @handle-remove-book-display="handleRemoveBookDisplay"
      @open-search-dialog="$refs.SearchDialogRef.openSearchDialog(bookDetail)"
      @get-book-info="$refs.SearchDialogRef.getBookInfo(bookDetail)"
      @search-from-tag="searchFromTag"
      @jump-mange-detail="jumpMangeDetail"
      @add-to-history="addBookToHistory"
    />
    <InternalViewer
      ref="InternalViewerRef"
      @to-next-manga="toNextManga"
      @to-next-manga-random="toNextMangaRandom"
      @update-window-title="updateWindowTitle"
      @rescan-book="(book) => $refs.BookDetailDialogRef.rescanBook(book)"
    />
    <FolderTree ref="FolderTreeRef" @chunk-list="chunkList"/>
    <TagGraph ref="TagGraphRef" @search="handleSearchString"/>
    <SearchDialog ref="SearchDialogRef"/>
    <Setting ref="SettingRef" @load-book-list="loadBookList" @load-collection-list="loadCollectionList"/>
  </el-config-provider>
</template>

<script>
import { defineComponent } from 'vue'
import { Setting as SettingIcon, FullScreen, Edit } from '@element-plus/icons-vue'
import { ArrowTrendingLines20Filled, Collections24Regular, Search32Filled, Save16Regular } from '@vicons/fluent'
import { MdShuffle, MdRefresh, MdCodeDownload, MdExit } from '@vicons/ionicons4'
import { TreeViewAlt, CicsSystemGroup, TagGroup } from '@vicons/carbon'

import { getWidth, fetchRecentReads } from './utils.js'

import Setting from './components/Setting.vue'
import TagGraph from './components/TagGraph.vue'
import InternalViewer from './components/InternalViewer.vue'
import SearchDialog from './components/SearchDialog.vue'
import BookDetailDialog from './components/BookDetailDialog.vue'
import FolderTree from './components/FolderTree.vue'
import BookCard from './components/BookCard.vue'
import BookCardCollection from './components/BookCardCollection.vue'
import EditView from './components/EditView.vue'
import RandomTags from './components/RandomTags.vue'

import { mapWritableState, mapActions } from 'pinia'
import { useAppStore } from './pinia.js'

export default defineComponent({
  components: {
    Setting,
    TagGraph,
    InternalViewer,
    SearchDialog,
    BookDetailDialog,
    FolderTree,
    BookCard,
    BookCardCollection,
    EditView,
    RandomTags,
  },
  setup () {
    return {
      SettingIcon, FullScreen, Edit,
      Collections24Regular, Search32Filled, ArrowTrendingLines20Filled, Save16Regular,
      MdRefresh, MdCodeDownload, MdExit, MdShuffle,
      TreeViewAlt, CicsSystemGroup, TagGroup
    }
  },
  data () {
    return {
      // home
      searchString: '',
      currentPage_: 1,
      progress: 0,
      randomTags: [],
      visibilityMap: {},
      buttonLoadBookListLoading: false,
      buttonGetMetadatasLoading: false,
      detailOpen: false,
      metadataMenuOpen: false,
      wnacgScope: 'unsynced',
      actionHistory: [],
      // collection
      drawerVisibleCollection: false,
      openCollectionTitle: undefined,
      // move file
      moveFileDialogVisible: false,
      moveFileTargetBook: null,
      moveFileTargetFolder: null,
    }
  },
  computed: {
    ...mapWritableState(useAppStore, [
      'cat2letter',
      'keyMap',
      'categoryOption',
      'setting',
      'bookDetail',
      'bookList',
      'displayBookList',
      'chunkDisplayBookList',
      'collectionList',
      'openCollectionBookList',
      'serviceAvailable',
      'sortValue',
      'editCollectionView',
      'editTagView',
      'folderTreeData',
      'localeFile',
      'displayBookCount',
      'tagList',
      'tag2cat',
      'customOptions',
      'visibleChunkDisplayBookList',
    ]),
    wnacgScopeOptions () {
      const total = this.bookList.length
      const unsynced = this.bookList.filter(b => b.status !== 'tagged').length
      const synced = total - unsynced
      const t = this.$t.bind(this)
      return [
        { value: 'all',     label: t('m.scopeAll'),     count: total },
        { value: 'unsynced', label: t('m.scopeUnsynced'), count: unsynced },
        { value: 'synced',   label: t('m.scopeSynced'),   count: synced },
      ]
    },
    currentPage: {
      get () {
        return this.currentPage_
      },
      set (val) {
        const pageLimit = Math.ceil(this.displayBookCount / this.setting.pageSize)
        if (Number.isInteger(val)) {
          if (val < 1) {
            this.currentPage_ = 1
          } else if (val > pageLimit) {
            this.currentPage_ = pageLimit
          } else {
            this.currentPage_ = val
          }
        }
      }
    },
  },
  mounted () {
    ipcRenderer.on('send-message', (event, arg) => {
      this.printMessage('info', arg)
      if (arg.includes('failed')) {
        console.error(arg)
      } else {
        console.log(arg)
      }
    })
    ipcRenderer.invoke('load-setting')
    .then(async (res) => {
      this.setting = res
      if (this.setting.loadOnStart) {
        // display exist books first then load new books
        await this.loadBookList()
        this.loadBookList(true)
      } else {
        this.loadBookList()
      }
    })
    this.sortValue = localStorage.getItem('sortValue')
    this.sortValue = this.sortValue === 'null' ? undefined : this.sortValue === 'undefined' ? undefined : this.sortValue
    window.addEventListener('keydown', this.resolveKey)
    window.addEventListener('wheel', this.resolveWheel)
    window.addEventListener('mousedown', this.resolveMouseDown)
    ipcRenderer.on('send-action', async (event, arg) => {
      switch (arg.action) {
        case 'setting':
          this.$refs.SettingRef.dialogVisibleSetting = true
          this.$refs.SettingRef.activeSettingPanel = 'general'
          break
        case 'about':
          this.$refs.SettingRef.dialogVisibleSetting = true
          this.$refs.SettingRef.activeSettingPanel = 'about'
          break
        case 'accelerator':
          this.$refs.SettingRef.dialogVisibleSetting = true
          this.$refs.SettingRef.activeSettingPanel = 'accelerator'
          break
        case 'send-progress':
          this.progress = +arg.progress > 1 ? 100 : +arg.progress < 0 ? 0 : +arg.progress * 100
          break
        case 'tag-fail-non-tag-book':
          if (this.currentUI() === 'home') {
            for (const book of this.displayBookList) {
              if (book.status === 'non-tag' && this.isBook(book) && this.isVisibleBook(book)) {
                book.status = 'tag-failed'
                await this.saveBook(book)
              }
            }
          }
          break
      }
    })
  },
  beforeUnmount () {
    window.removeEventListener('keydown', this.resolveKey)
    window.removeEventListener('wheel', this.resolveWheel)
    window.removeEventListener('mousedown', this.resolveMouseDown)
  },
  watch: {
    bookList () {
      this.handleSortChange(this.sortValue, this.bookList)
    },
    wnacgScope () {
      this.handleSortChange(this.sortValue, this.bookList)
    },
  },
  methods: {
    ...mapActions(useAppStore, [
      'isBook',
      'isVisibleBook',
      'printMessage',
      'getDisplayTitle',
      'resetMetadata',
      'saveBook',
      'copyTagClipboard',
      'pasteTagClipboard',
      'filterFolderMethod',
    ]),

    // base function
    currentUI () {
      if (document.activeElement.tagName === 'INPUT' || document.activeElement.tagName === 'TEXTAREA') {
        return 'inputing'
      }
      if (!!document.querySelector('.is-message-box')) {
        return 'message-box'
      }
      if (this.$refs.SettingRef.dialogVisibleSetting) {
        return 'setting'
      }
      if (this.$refs.SearchDialogRef.dialogVisibleEhSearch) {
        return 'search-dialog'
      }
      if (this.$refs.InternalViewerRef.drawerVisibleViewer) {
        if (this.$refs.InternalViewerRef.showThumbnail) {
          return 'viewer-thumbnail'
        } else {
          return 'viewer-content'
        }
      }
      if (this.$refs.InternalViewerRef.isComicReadDisplay) {
        return 'viewer-comicread'
      }
      if (this.$refs.BookDetailDialogRef.dialogVisibleBookDetail) {
        if (this.$refs.BookDetailDialogRef.editingTag) {
          return 'edit-tag'
        } else {
          return 'bookdetail'
        }
      }
      if (this.$refs.TagGraphRef.dialogVisibleGraph) {
        return 'tag-graph'
      }
      if (this.$refs.FolderTreeRef.sideVisibleFolderTree) {
        return 'folder-tree'
      }
      if (this.$refs.EditViewRef.editCollectionView) {
        return 'edit-collection'
      }
      if (this.$refs.EditViewRef.editTagView) {
        return 'edit-group-tag'
      }
      if (this.drawerVisibleCollection) {
        return 'collection'
      }
      return 'home'
    },
    resolveKey (event) {
      let next, prev
      if (this.setting.reverseLeftRight) {
        ;({ next, prev } = this.keyMap.reverse)
      } else {
        ;({ next, prev } = this.keyMap.normal)
      }
      const currentUIValue = this.currentUI()
      const bookEachLine = Math.floor(getWidth(document.querySelector('.book-card-area div:first-child'), 'width') / getWidth(document.querySelector('.book-card'), 'full'))
      if (currentUIValue !== 'inputing') {
        if (event.key === 'Backspace') {
          document.dispatchEvent(new KeyboardEvent('keydown', {key: 'Escape'}))
          return
        }
      }
      if (currentUIValue === 'viewer-content' || currentUIValue === 'viewer-thumbnail') {
        if (event.key === 'PageDown') {
          if (event.shiftKey) {
            this.toNextMangaRandom()
          } else {
            this.toNextManga(1)
          }
        } else if (event.key === 'PageUp') {
          this.toNextManga(-1)
        } else if (event.key === '=') {
          this.$refs.InternalViewerRef.showThumbnail = !this.$refs.InternalViewerRef.showThumbnail
        }
        if (currentUIValue === 'viewer-content') {
          if (this.$refs.InternalViewerRef.imageStyleType === 'single' || this.$refs.InternalViewerRef.imageStyleType === 'double') {
            if (event.key === next || event.key === 'ArrowDown' || event.key === ' ') {
              this.$refs.InternalViewerRef.currentImageIndex += 1
            } else if (event.key === prev || event.key === 'ArrowUp') {
              this.$refs.InternalViewerRef.currentImageIndex -= 1
            } else if (event.key === 'Home') {
              this.$refs.InternalViewerRef.currentImageIndex = 0
            } else if (event.key === 'End') {
              if (this.$refs.InternalViewerRef.imageStyleType === 'single') {
                this.$refs.InternalViewerRef.currentImageIndex = this.$refs.InternalViewerRef.viewerImageList.length - 1
              } else if (this.$refs.InternalViewerRef.imageStyleType === 'double') {
                this.$refs.InternalViewerRef.currentImageIndex = this.$refs.InternalViewerRef.viewerImageListDouble.length - 1
              }
            }
            if (this.$refs.InternalViewerRef.imageStyleType === 'double') {
              if (event.key === "/") {
                this.$refs.InternalViewerRef.insertEmptyPageIndex = this.$refs.InternalViewerRef.currentImageIndex
                this.$refs.InternalViewerRef.insertEmptyPage = !this.$refs.InternalViewerRef.insertEmptyPage
              }
            }
          } else if (this.$refs.InternalViewerRef.imageStyleType === 'scroll') {
            if (event.key === prev || event.key === 'ArrowUp') {
              if (event.ctrlKey) {
                document.querySelector('.viewer-drawer .el-drawer__body').scrollBy(0, - window.innerHeight / 10)
              } else {
                document.querySelector('.viewer-drawer .el-drawer__body').scrollBy(0, - window.innerHeight / 1.2)
              }
            } else if (event.key === next || event.key === 'ArrowDown' || event.key === ' ') {
              if (event.ctrlKey) {
                document.querySelector('.viewer-drawer .el-drawer__body').scrollBy(0, window.innerHeight / 10)
              } else {
                document.querySelector('.viewer-drawer .el-drawer__body').scrollBy(0, window.innerHeight / 1.2)
              }
            } else if (event.key === 'Home') {
              document.querySelector('.viewer-drawer .el-drawer__body').scrollTop = 0
            } else if (event.key === 'End') {
              document.querySelector('.viewer-drawer .el-drawer__body').scrollTop = document.querySelector('.viewer-drawer .el-drawer__body').scrollHeight
            }
          }
        }
      } else if (currentUIValue === 'viewer-comicread') {
        // do nothing for now
      } else if (currentUIValue === 'bookdetail') {
        if (event.key === 'Enter') {
          event.preventDefault()
          this.$refs.InternalViewerRef.viewManga(this.bookDetail)
        } else if (event.key === "'") {
          this.$refs.BookDetailDialogRef.openLocalBook(this.bookDetail)
        } else if (event.key === 'Delete') {
          this.$refs.BookDetailDialogRef.deleteLocalBook(this.bookDetail)
        } else if (event.key === 'PageDown') {
          if (event.shiftKey) {
            this.jumpMangeDetailRandom()
          } else {
            this.jumpMangeDetail(1)
          }
        } else if (event.key === 'PageUp') {
          this.jumpMangeDetail(-1)
        }
      } else if (currentUIValue === 'home') {
        if (event.key === 'Enter') {
          event.preventDefault()
          document.activeElement.querySelector('.book-cover').click()
        } else if (event.key === 'F5') {
          this.loadBookList(true)
        } else if (event.key === 'F6' || (event.ctrlKey && event.key === 'l')) {
          document.querySelector('.search-input .el-input__inner').select()
        } else if (event.ctrlKey && event.key === 's') {
          this.shuffleBook()
        } else if (event.key === 'PageUp') {
          event.preventDefault()
          this.currentPage -= 1
          this.handleCurrentPageChange(this.currentPage)
        } else if (event.key === 'PageDown') {
          event.preventDefault()
          this.currentPage += 1
          this.handleCurrentPageChange(this.currentPage)
        } else if (event.key === 'ArrowDown') {
          event.preventDefault()
          this.jumpBookByTabindex(bookEachLine, '.book-card-area')
        } else if (event.key === 'ArrowUp') {
          event.preventDefault()
          this.jumpBookByTabindex(-bookEachLine, '.book-card-area')
        } else if (event.key === 'ArrowLeft') {
          event.preventDefault()
          this.jumpBookByTabindex(-1, '.book-card-area')
        } else if (event.key === 'ArrowRight') {
          event.preventDefault()
          this.jumpBookByTabindex(1, '.book-card-area')
        }
      } else if (currentUIValue === 'collection') {
        if (event.key === 'Enter') {
          document.activeElement.querySelector('.book-cover').click()
        } else if (event.key === 'ArrowDown') {
          this.jumpBookByTabindex(bookEachLine, '.collection-drawer')
        } else if (event.key === 'ArrowUp') {
          this.jumpBookByTabindex(-bookEachLine, '.collection-drawer')
        } else if (event.key === 'ArrowLeft') {
          this.jumpBookByTabindex(-1, '.collection-drawer')
        } else if (event.key === 'ArrowRight') {
          this.jumpBookByTabindex(1, '.collection-drawer')
        }
      }
    },
    resolveWheel (event) {
      if (event.ctrlKey) {
        const level = electronFunction['get-zoom-level']()
        if (event.deltaY > 0) {
          electronFunction['set-zoom-level'](level - 1)
        } else {
          electronFunction['set-zoom-level'](level + 1)
        }
      }
    },
    resolveMouseDown (event) {
      const currentUIValue = this.currentUI()
      if (event.button === 3) {
        if (currentUIValue === 'viewer-comicread') {
          this.$refs.InternalViewerRef.closeComicReader()
          return
        }
        document.dispatchEvent(new KeyboardEvent('keydown', {key: 'Escape'}))
        // clear search result when at home page
        if (currentUIValue === 'home') {
          this.handleSearchStringChange()
          this.$refs.FolderTreeRef.resetSelect()
        }
      } else if (event.button === 4) {
        if (currentUIValue !== 'viewer-content' && currentUIValue !== 'viewer-thumbnail' && currentUIValue !== 'viewer-comicread') {
          this.revertAction()
        }
      }
    },
    switchFullscreen () {
      ipcRenderer.invoke('switch-fullscreen')
    },
    customChunk (list, size, index) {
      const result = []
      let count = 0
      let countIndex = 0
      _.forEach(list, (book) => {
        if (countIndex === index) result.push(book)
        if (this.isVisibleBook(book)) count++
        if (count >= size) {
          countIndex++
          count = 0
        }
        if (countIndex > index) return false
      })
      return result
    },
    sortList(label) {
      return (a, b) => {
        if (_.get(a, label) && _.get(b, label)) {
          if (_.get(a, label) > _.get(b, label)) {
            return -1
          } else if (_.get(a, label) < _.get(b, label)) {
            return 1
          } else {
            return 0
          }
        } else if (_.get(a, label)) {
          return -1
        } else if (_.get(b, label)) {
          return 1
        } else {
          return 0
        }
      }
    },
    async loadBookList (scan) {
      try {
        this.buttonLoadBookListLoading = true
        const res = await ipcRenderer.invoke('load-book-list', scan)
        const bookList = this.prepareBookList(res)
        await this.loadCollectionList(bookList)
        this.bookList = bookList
        await this.$refs.FolderTreeRef.geneFolderTree()
        this.$refs.FolderTreeRef.resetSelect()
        this.$refs.EditViewRef.selectBookList = []
        this.buttonLoadBookListLoading = false
      } catch (error) {
        this.buttonLoadBookListLoading = false
        console.error(error)
      }
      if (scan) this.printMessage('success', this.$t('c.scanComplete'))
    },
    prepareBookList (bookList) {
      bookList.forEach(book => {
        if (Number.isInteger(book.filecount) && Number.isInteger(book.pageCount) && Math.abs(book.filecount - book.pageCount) > 5) book.pageDiff = true
      })
      return bookList
    },
    updateWindowTitle (book) {
      const title = this.getDisplayTitle(book)
      ipcRenderer.invoke('update-window-title', title)
    },

    // home header
    async getBookListMetadata () {
      try {
        this.buttonGetMetadatasLoading = true
        let bookList
        if (this.setting.batchTagfailedBook) {
          bookList = this.bookList.filter(book => book.status === 'tag-failed' || book.status === 'non-tag')
        } else {
          bookList = this.bookList.filter(book => book.status === 'non-tag')
        }
        if (this.setting.onlyGetMetadataOfSelectedFolder) {
          bookList = bookList.filter(book => !book.folderHide)
        }
        await this.$refs.SearchDialogRef.getBooksMetadata(bookList, this.setting.requireGap || 10000)
        this.buttonGetMetadatasLoading = false
      } catch (error) {
        this.buttonGetMetadatasLoading = false
        console.error(error)
      }
    },
    async getBookListMetadataWnacg () {
      try {
        this.buttonGetMetadatasLoading = true
        let bookList
        switch (this.wnacgScope) {
          case 'synced':
            bookList = this.bookList.filter(book => book.status === 'tagged')
            break
          case 'unsynced':
            bookList = this.bookList.filter(book => book.status !== 'tagged')
            break
          case 'all':
          default:
            bookList = [...this.bookList]
            break
        }
        if (this.setting.onlyGetMetadataOfSelectedFolder) {
          bookList = bookList.filter(book => !book.folderHide)
        }
        if (!bookList.length) {
          this.buttonGetMetadatasLoading = false
          this.$message.info(this.$t('m.noBookToProcess'))
          return
        }
        await this.$refs.SearchDialogRef.getBooksMetadataWnacg(bookList, 1500)
        this.buttonGetMetadatasLoading = false
      } catch (error) {
        this.buttonGetMetadatasLoading = false
        console.error(error)
      }
    },
    shuffleBook () {
      this.sortValue = 'shuffle'
      this.displayBookList = _.shuffle(this.displayBookList)
      this.chunkList()
    },
    handleSortChange (val, bookList) {
      if (!bookList) bookList = this.bookList
      switch(val){
        case 'mark':
          this.displayBookList = _.filter(this.bookList, 'mark')
          break
        case 'collection':
          this.displayBookList = _.filter(this.bookList, 'isCollection')
          break
        case 'hidden':
          this.displayBookList = _.filter(this.bookList, 'hiddenBook')
          break
        case 'recentRead':
          const recentReads =  fetchRecentReads()
          this.displayBookList = _.uniqBy(
            recentReads.map(id => this.bookList.find(book => {
              if (book.collectionHide) return false
              if (book.isCollection) return book.ids.includes(id)
              return book.id === id
            }))
            .filter(book => book !== undefined),
            'id'
          )
          break
        case 'shuffle':
          this.displayBookList = _.shuffle(bookList)
          break
        case 'addAscend':
          this.displayBookList = bookList.toSorted(this.sortList('date')).toReversed()
          break
        case 'addDescend':
          this.displayBookList = bookList.toSorted(this.sortList('date'))
          break
        case 'mtimeAscend':
          this.displayBookList = bookList.toSorted(this.sortList('mtime')).toReversed()
          break
        case 'mtimeDescend':
          this.displayBookList = bookList.toSorted(this.sortList('mtime'))
          break
        case 'postAscend':
          this.displayBookList = bookList.toSorted(this.sortList('posted')).toReversed()
          break
        case 'postDescend':
          this.displayBookList = bookList.toSorted(this.sortList('posted'))
          break
        case 'scoreAscend':
          this.displayBookList = bookList.toSorted(this.sortList('rating')).toReversed()
          break
        case 'scoreDescend':
          this.displayBookList = bookList.toSorted(this.sortList('rating'))
          break
        case 'readCountAscend':
          this.displayBookList = bookList.toSorted(this.sortList('readCount')).toReversed()
          break
        case 'readCountDescend':
          this.displayBookList = bookList.toSorted(this.sortList('readCount'))
          break
        case 'artistAscend':
          this.displayBookList = bookList.toSorted(this.sortList('tags.artist')).toReversed()
          break
        case 'artistDescend':
          this.displayBookList = bookList.toSorted(this.sortList('tags.artist'))
          break
        case 'titleAscend':
          this.displayBookList = bookList.toSorted((a, b) => this.getDisplayTitle(b).localeCompare(this.getDisplayTitle(a), undefined, {numeric: true, sensitivity: 'base'})).toReversed()
          break
        case 'titleDescend':
          this.displayBookList = bookList.toSorted((a, b) => this.getDisplayTitle(b).localeCompare(this.getDisplayTitle(a), undefined, {numeric: true, sensitivity: 'base'}))
          break
        case 'pageAscend':
          this.displayBookList = bookList.toSorted(this.sortList('pageCount')).toReversed()
          break
        case 'pageDescend':
          this.displayBookList = bookList.toSorted(this.sortList('pageCount'))
          break
        default:
          this.displayBookList = this.bookList
          break
      }
      // wnacg scope 叠加过滤（全部/未同步/已同步）同时作用于页面展示
      this.applyWnacgScopeFilter()
      this.chunkList()
      localStorage.setItem('sortValue', val)
    },
    applyWnacgScopeFilter () {
      if (!this.wnacgScope || this.wnacgScope === 'all') return
      this.displayBookList = this.displayBookList.filter(b => {
        if (b.isCollection) return true // 合集不参与状态过滤
        if (this.wnacgScope === 'unsynced') return b.status !== 'tagged'
        if (this.wnacgScope === 'synced') return b.status === 'tagged'
        return true
      })
    },
    querySearch (queryString, callback) {
      let result = []
      const options = this.customOptions.concat(this.tagList)
      if (queryString) {
        const keywords = [...queryString.matchAll(/\s+(?=(?:[^\'"]*[\'"][^\'"]*[\'"])*[^\'"]*$)/g)]
        if (!_.isEmpty(keywords)) {
          const nextKeyword = queryString.replace(/(~|-)?[\p{L}\d]+:"[- ._()\p{L}\d]+"\$/gu, '').trim()
          if (nextKeyword[0] === '-' || nextKeyword[0] === '~') {
            result = _.filter(options, (str) => {
              return _.includes(str.value.toLowerCase(), nextKeyword.slice(1).toLowerCase())
              || _.includes(str.label.toLowerCase(), nextKeyword.slice(1).toLowerCase())
            })
          } else {
            result = _.filter(options, (str) => {
              return _.includes(str.value.toLowerCase(), nextKeyword.toLowerCase())
              || _.includes(str.label.toLowerCase(), nextKeyword.toLowerCase())
            })
          }
        } else {
          if (queryString[0] === '-' || queryString[0] === '~') {
            result = _.filter(options, (str) => {
              return _.includes(str.value.toLowerCase(), queryString.slice(1).toLowerCase())
              || _.includes(str.label.toLowerCase(), queryString.slice(1).toLowerCase())
            })
          } else {
            result = _.filter(options, (str) => {
              return _.includes(str.value.toLowerCase(), queryString.toLowerCase())
              || _.includes(str.label.toLowerCase(), queryString.toLowerCase())
            })
          }
        }
      } else {
        result = options
      }
      callback(result)
    },
    handleSearchStringChange (val) {
      if (!val) {
        this.searchString = ''
        this.handleSortChange(this.sortValue, this.bookList)
      }
    },
    handleInput (val) {
      try {
        if (/^[\p{L}\d]+:"[- ._()\p{L}\d]+"\$$/u.test(val)
            && this.searchString.trim() !== val.trim()) {
          const keywords = [...this.searchString.trim().matchAll(/\s+(?=(?:[^\'"]*[\'"][^\'"]*[\'"])*[^\'"]*$)/g)]
          if (!_.isEmpty(keywords)) {
            const keyword = this.searchString.replace(/(~|-)?[\p{L}\d]+:"[- ._()\p{L}\d]+"\$/gu, '').trim()
            const matches = this.searchString.match(/(~|-)?[\p{L}\d]+:"[- ._()\p{L}\d]+"\$/gu)
            if (keyword[0] === '-') {
              this.searchString = matches.concat([`-${val}`]).join(' ')
            } else if (keyword[0] === '~') {
              this.searchString = matches.concat([`~${val}`]).join(' ')
            } else {
              this.searchString = matches.concat([val]).join(' ')
            }
          } else {
            const keyword = this.searchString.trim()
            if (keyword[0] === '-') {
              this.searchString = `-${val}`
            } else if (keyword[0] === '~') {
              this.searchString = `~${val}`
            } else {
              this.searchString = val
            }
          }
        } else {
          this.searchString = val
          this.searchString = this.searchString.replace(/\|{3}/, ' ')
        }
      } catch {
        this.searchString = val
      }
    },
    searchBook (addToHistory = true) {
      const checkCondition = (bookString, bookInfo) => {
        const searchStringArray = this.searchString ? this.searchString.split(/\s+(?=(?:[^\'"]*[\'"][^\'"]*[\'"])*[^\'"]*$)/) : []
        const orCondition = _.filter(searchStringArray, (str) => str.startsWith('~'))
        const andCondition = _.filter(searchStringArray, (str) => !str.startsWith('~'))
        return _.some([andCondition, ...orCondition], (condition) => {
          if (_.isArray(condition)) {
            return _.every(condition, (str) => {
              try {
                if (_.startsWith(str, ':')) {
                  const type = str.slice(1, 6)
                  if (str[6] === '>') {
                    switch (type) {
                      case 'mtime':
                      case 'atime':
                      case 'ptime':
                        return bookInfo[type] >= new Date(str.slice(7))
                      case 'count':
                        return bookInfo[type] > parseInt(str.slice(7), 10)
                    }
                  } else if (str[6] === '<') {
                    switch (type) {
                      case 'mtime':
                      case 'atime':
                      case 'ptime':
                        return bookInfo[type] <= new Date(str.slice(7))
                      case 'count':
                        return bookInfo[type] < parseInt(str.slice(7), 10)
                    }
                  } else if (str[6] === '=') {
                    switch (type) {
                      case 'mtime':
                      case 'atime':
                      case 'ptime':
                        return bookInfo[type].toLocaleDateString() === new Date(str.slice(7)).toLocaleDateString()
                      case 'count':
                        return bookInfo[type] === parseInt(str.slice(7), 10)
                    }
                  } else {
                    return false
                  }
                } else if (_.startsWith(str, '-')) {
                  return !bookString.includes(str.slice(1).replace(/["']/g, '').replace(/[$]/g, '"').toLowerCase())
                } else {
                  return bookString.includes(str.replace(/["']/g, '').replace(/[$]/g, '"').toLowerCase())
                }
              } catch {
                return false
              }
            })
          } else {
            return bookString.includes(condition.slice(1).replace(/["']/g, '').replace(/[$]/g, '"').toLowerCase())
          }
        })
      }
      this.displayBookList = _.filter(this.bookList, (book) => {
        const bookString = JSON.stringify(
          _.assign(
            {},
            _.pick(book, ['title', 'title_jpn', 'status', 'filepath', 'url', 'pageDiff']),
            {
              tags: _.map(book.tags, (tags, cat) => {
                const letter = this.cat2letter[cat] ? this.cat2letter[cat] : cat
                return _.map(tags, (tag) => `${letter}:${tag}`).concat(_.map(tags, (tag) => `${cat}:${tag}`))
              }),
              category: `cat:${book.category}`,
            }
          )
        ).toLowerCase()
        const bookInfo = {
          mtime: new Date(book.mtime),
          atime: new Date(book.date),
          ptime: new Date(book.posted * 1000),
          count: book.readCount
        }
        return checkCondition(bookString, bookInfo)
      })
      if (!this.sortValue || ['mark', 'hidden', 'collection'].includes(this.sortValue)) this.sortValue = 'addDescend'
      this.handleSortChange(this.sortValue, this.displayBookList)
      if (this.currentUI() === 'edit-group-tag') {
        this.$refs.EditViewRef.selectBookList = []
        this.displayBookList.forEach(book => book.selected = false)
      } else if (addToHistory) {
        this.actionHistory.push({type: 'search', value: this.searchString})
      }
    },
    handleSearchString (string) {
      this.$refs.BookDetailDialogRef.dialogVisibleBookDetail = false
      this.drawerVisibleCollection = false
      this.searchString = string
      this.searchBook()
    },
    revertAction () {
      let action = this.actionHistory.pop()
      switch (action?.type) {
        case 'search':
          if (action?.value === this.searchString && this.currentUI() === 'home') {
            this.revertAction()
            return
          }
          if (action?.value !== undefined) {
            this.$refs.BookDetailDialogRef.dialogVisibleBookDetail = false
            this.drawerVisibleCollection = false
            this.searchString = action.value
            this.searchBook(false)
          }
          break
        case 'openBook':
          if (action?.value === this.bookDetail?.id && this.currentUI() === 'bookdetail') {
            this.revertAction()
            return
          }
          if (action?.value !== undefined) {
            const book = this.bookList.find(b => b.id === action.value)
            if (book) this.$refs.BookDetailDialogRef.openBookDetail(book, false)
          }
          break
        default:
          this.$refs.BookDetailDialogRef.dialogVisibleBookDetail = false
          this.handleSearchStringChange()
          this.printMessage('info', this.$t('c.noMoreActionHistory'))
          break
      }
    },
    searchFromTag (tag, cat) {
      this.$refs.BookDetailDialogRef.dialogVisibleBookDetail = false
      this.drawerVisibleCollection = false
      if (cat) {
        const letter = this.cat2letter[cat] ? this.cat2letter[cat] : cat
        this.searchString = `${letter}:"${tag}"$`
      } else {
        this.searchString = `"${tag}"$`
      }
      this.searchBook()
    },
    // home main
    handleClickCover (book) {
      switch (this.setting.directEnter) {
        case 'internalViewer':
          this.$refs.InternalViewerRef.viewManga(book)
          break
        case 'externalViewer':
          this.$refs.BookDetailDialogRef.openLocalBook(book)
          break
        default:
          this.$refs.BookDetailDialogRef.openBookDetail(book)
          break
      }
    },
    addBookToHistory (id) {
      if (id) this.actionHistory.push({type: 'openBook', value: id})
    },
    jumpBookByTabindex (step, container) {
      try {
        const activeElement = document.activeElement
        if (!document.querySelector(container).contains(activeElement)) {
          throw new Error('active element not in container')
        }
        const tabIndexNow = activeElement.getAttribute('tabindex')
        const tabIndexNext = parseInt(tabIndexNow, 10) + step
        if (!(tabIndexNext >= 1)) throw new Error('detect illegal tabindex')
        document.querySelector(`${container} div[tabindex="${tabIndexNext}"]`).focus()
      } catch (error) {
        console.log(error)
        document.querySelector(`${container} div[tabindex="1"]`).focus()
      }
    },
    loadBookCardContent (id) {
      this.visibilityMap[id] = true
    },
    unloadBookCardContent (id) {
      this.visibilityMap[id] = false
    },
    chunkList () {
      this.currentPage = 1
      this.chunkDisplayBookList = this.customChunk(this.displayBookList, this.setting.pageSize, 0)
      this.scrollMainPageTop()
    },
    handleSizeChange () {
      this.chunkList()
      this.$refs.SettingRef.saveSetting()
      this.scrollMainPageTop()
    },
    handleCurrentPageChange (currentPage) {
      this.visibilityMap = {}
      this.chunkDisplayBookList = this.customChunk(this.displayBookList, this.setting.pageSize, currentPage - 1)
      this.scrollMainPageTop()
    },
    scrollMainPageTop () {
      document.getElementsByClassName('book-card-area')[0].scrollTop = 0
    },

    async getMetadataFromClipboardLink (book) {
      const text = await ipcRenderer.invoke('read-text-from-clipboard')
      const url = text.trim()
      if (url) {
        book.url = url
        this.$refs.SearchDialogRef.getBookInfo(book)
      }
    },
    onBookContextMenu (e, book) {
      e.preventDefault()
      this.$contextmenu({
        x: e.x,
        y: e.y,
        items: [
          {
            label: this.$t('m.getMetadata'),
            onClick: () => {
              this.$refs.SearchDialogRef.openSearchDialog(book)
            }
          },
          {
            label: this.$t('m.resetMetadata'),
            onClick: () => {
              this.resetMetadata(book)
            }
          },
          {
            label: this.$t('m.openMangaFileLocation'),
            onClick: () => {
              this.$refs.BookDetailDialogRef.showFile(book.filepath)
            }
          },
          {
            label: this.$t('m.moveFile'),
            onClick: () => {
              this.handleMoveFile(book)
            }
          },
          {
            label: this.$t('m.deleteFile'),
            onClick: () => {
              this.$refs.BookDetailDialogRef.deleteLocalBook(book)
            }
          },
          {
            label: this.$t('m.hideManga') + "/" + this.$t('m.showManga'),
            onClick: () => {
              this.$refs.BookDetailDialogRef.triggerHiddenBook(book)
            }
          },
          {
            label: this.$t('m.copyTagClipboard'),
            onClick: () => {
              this.copyTagClipboard(book)
            }
          },
          {
            label: this.$t('m.pasteTagClipboard'),
            onClick: () => {
              this.pasteTagClipboard(book)
            }
          },
          {
            label: this.$t('m.getMetadataFromClipboardLink'),
            onClick: () => {
              this.getMetadataFromClipboardLink(book)
            }
          },
        ]
      })
    },

    handleMoveFile (book) {
      this.moveFileTargetBook = book
      this.moveFileTargetFolder = null
      this.moveFileDialogVisible = true
    },
    async confirmMoveFile () {
      if (!this.moveFileTargetBook || !this.moveFileTargetFolder) {
        this.printMessage('error', this.$t('c.moveError'))
        return
      }
      try {
        const newFilePath = await ipcRenderer.invoke('move-local-book', this.moveFileTargetBook.filepath, _.cloneDeep(this.moveFileTargetFolder))
        if (newFilePath) {
          this.moveFileTargetBook.filepath = newFilePath
          await this.saveBook(this.moveFileTargetBook)
        }
      } catch (e) {
        console.error(e)
      }
      this.moveFileDialogVisible = false
      this.moveFileTargetBook = null
      this.moveFileTargetFolder = null
    },

    // collection view function
    async loadCollectionList (bookList = null) {
      if (!bookList) {
        bookList = this.bookList
      }
      this.collectionList = await ipcRenderer.invoke('load-collection-list')

      // 创建查找映射表，避免重复遍历
      const bookMap = new Map(bookList.flatMap(book => [[book.hash, book], [book.id, book]]))

      _.forEach(this.collectionList, collection => {
        let collectBook = _.compact(collection.list.map(hash_id => {
          return bookMap.get(hash_id)
        }))
        collectBook = _.flatten(collectBook)
        collection.list = [...new Set(collectBook.map(book => book.hash))]
        collectBook.forEach(book => book.collectionHide = true)
        const date = _.last(_.compact(_.sortBy(collectBook.map(book => book.date))))
        const posted = _.last(_.compact(_.sortBy(collectBook.map(book => book.posted))))
        const rating = _.last(_.compact(_.sortBy(collectBook.map(book => book.rating))))
        const mtime = _.last(_.compact(_.sortBy(collectBook.map(book => book.mtime))))
        const mark = _.some(collectBook, 'mark')
        const pageDiff = _.some(collectBook, 'pageDiff') ? true : undefined
        const readCount = _.max(collectBook.map(book => book.readCount))
        const pageCount = _.sum(collectBook.map(book => book.pageCount))
        const tags = _.mergeWith({}, ...collectBook.map(book => book.tags), (obj, src) => {
          if (_.isArray(obj) && _.isArray(src)) {
            return [...new Set(obj.concat(src))]
          } else {
            return src
          }
        })
        const ids = collectBook.map(book => book.id)
        const title_jpn = collectBook.map(book => book.title+book.title_jpn).join(',')
        const filepath = collectBook.map(book => book.filepath).join(',')
        const category = [...new Set(collectBook.map(book => book.category))].join(',')
        const status = [...new Set(collectBook.map(book => book.status))].join(',')
        if (!_.isEmpty(collectBook)) {
          bookList.push({
            title: collection.title,
            id: collection.id,
            coverPath: collectBook?.[0]?.coverPath,
            date, posted, rating, mtime, mark, tags, title_jpn, category, status, pageDiff, readCount, pageCount,
            list: collection.list,
            filepath,
            isCollection: true,
            chapterCount: collection?.list?.length,
            ids,
          })
        }
      })
    },
    openCollection (collection) {
      this.drawerVisibleCollection = true
      this.openCollectionBookList = _.compact(_.flatten(collection.list.map(hash_id => {
        return _.filter(this.bookList, book => book.id === hash_id || book.hash === hash_id)
      })))
      this.openCollectionTitle = collection.title
      this.$refs.EditViewRef.selectCollection = collection.id
    },
    editCurrentCollection () {
      this.drawerVisibleCollection = false
      this.$refs.EditViewRef.editCollectionView = true
      this.$refs.EditViewRef.handleSelectCollectionChange(this.$refs.EditViewRef.selectCollection)
    },
    previewManga (book) {
      this.$refs.InternalViewerRef.showThumbnail = true
      this.$refs.InternalViewerRef.viewManga(book, '83%')
    },

    // bookDetailView
    jumpMangeDetail (step) {
      const activeBookList = this.drawerVisibleCollection ? this.openCollectionBookList : _.filter(this.displayBookList, book => this.isBook(book) && this.isVisibleBook(book))
      const indexNow = _.findIndex(activeBookList, {id: this.bookDetail.id})
      const indexNext = indexNow + step
      if (indexNext >= 0 && indexNext < activeBookList.length) {
        this.$refs.BookDetailDialogRef.openBookDetail(activeBookList[indexNext])
      } else {
        this.printMessage('info', this.$t('c.outOfRange'))
      }
    },
    jumpMangeDetailRandom () {
      const activeBookList = this.drawerVisibleCollection ? this.openCollectionBookList : _.filter(this.displayBookList, book => this.isBook(book) && this.isVisibleBook(book))
      this.$refs.BookDetailDialogRef.openBookDetail(_.sample(activeBookList))
    },
    openContentView (book) {
      this.$refs.InternalViewerRef.showThumbnail = false
      this.$refs.InternalViewerRef.viewManga(book)
    },
    openThumbnailView (book) {
      this.$refs.InternalViewerRef.showThumbnail = true
      this.$refs.InternalViewerRef.viewManga(book)
    },
    handleRemoveBookDisplay () {
      this.chunkDisplayBookList = this.customChunk(this.displayBookList, this.setting.pageSize, this.currentPage - 1)
    },

    // internal viewer
    toNextManga (step) {
      this.$refs.InternalViewerRef.handleStopReadManga()
      const activeBookList = this.drawerVisibleCollection ? this.openCollectionBookList : _.filter(this.displayBookList, book => this.isBook(book) && this.isVisibleBook(book))
      const indexNow = _.findIndex(activeBookList, {id: this.bookDetail.id})
      const indexNext = indexNow + step
      if (indexNext >= 0 && indexNext < activeBookList.length) {
        const selectBook = activeBookList[indexNext]
        setTimeout(() => {
          this.bookDetail = selectBook
          this.$refs.InternalViewerRef.viewManga(selectBook)
          this.comments = []
          if (this.setting.showComment) this.getComments(selectBook.url)
        }, 500)
      } else {
        this.printMessage('info', this.$t('c.outOfRange'))
      }
    },
    toNextMangaRandom () {
      this.$refs.InternalViewerRef.handleStopReadManga()
      const activeBookList = this.drawerVisibleCollection ? this.openCollectionBookList : _.filter(this.displayBookList, book => this.isBook(book) && this.isVisibleBook(book))
      const selectBook = _.sample(activeBookList)
      setTimeout(() => {
        this.bookDetail = selectBook
        this.$refs.InternalViewerRef.viewManga(selectBook)
        this.comments = []
        if (this.setting.showComment) this.getComments(selectBook.url)
      }, 500)
    },
  }
})
</script>
<style lang='stylus'>
body
  margin: auto
  width: calc(100vw - 20px)
#app
  font-family: 'Inter', 'Segoe UI', 'PingFang SC', 'Microsoft YaHei', Avenir, Helvetica, Arial, sans-serif
  text-align: center
  margin-top: 12px

@keyframes striped-flow
  0%
    background-position: -100%
  to
    background-position: 100%

.pop-enter-active, .pop-leave-active
  transition: opacity 0.3s ease

.pop-enter-from, .pop-leave-to
  opacity: 0

#progressbar
  position: fixed
  top: 0
  left: 0
  height: 3px
  background-color: #3b82f6
  background-image: linear-gradient(90deg, #3b82f6, #7fd4ff, #3b82f6)
  background-size: 200% 100%
  animation: striped-flow 4s linear infinite
  border-radius: 0 3px 3px 0
  box-shadow: 0 0 12px rgba(59, 130, 246, 0.8)

.fullscreen-button
  position: absolute
  top: 39px
  left: calc(50vw - 22px)
  border-width: 0
  opacity: 0
  z-index: 3000!important
  .el-icon
    width: 20px
    svg
      height: 20px
      width: 20px
.fullscreen-button:hover
  opacity: 1
  background-color: #ffffff66

// ---------- layout ----------
.app-shell
  display: flex
  min-height: 100vh
.app-sidebar
  position: sticky
  top: 0
  display: flex
  flex-direction: column
  gap: 4px
  flex: none
  width: 212px
  height: 100vh
  padding: 14px 12px
  overflow-y: auto
  box-sizing: border-box
  background: linear-gradient(180deg, rgba(10, 20, 40, 0.96), rgba(7, 13, 27, 0.99))
  border-right: 1px solid rgba(59, 130, 246, 0.16)
.sidebar-nav
  display: flex
  flex-direction: column
  gap: 4px
  margin-top: 14px
.sidebar-spacer
  flex: 1
  min-height: 12px
.sidebar-item
  display: flex
  align-items: center
  gap: 10px
  width: 100%
  min-height: 40px
  padding: 0 12px
  border: none
  border-radius: 10px
  background: transparent
  color: var(--el-text-color-regular)
  font-size: 13px
  text-align: left
  cursor: pointer
  transition: background 0.16s ease, color 0.16s ease
  .el-icon
    flex: none
    font-size: 17px
  span
    overflow: hidden
    white-space: nowrap
    text-overflow: ellipsis
.sidebar-item:hover
  background: rgba(59, 130, 246, 0.12)
  color: var(--el-color-primary)
.sidebar-item:disabled
  opacity: 0.5
  cursor: default
.sidebar-item.is-active
  background: rgba(59, 130, 246, 0.16)
  color: var(--el-color-primary)
.sidebar-subgroup
  display: flex
  flex-direction: column
  gap: 2px
  margin: 2px 0 6px 16px
  padding-left: 8px
  border-left: 1px solid rgba(59, 130, 246, 0.24)
.sidebar-subgroup .sidebar-subitem
  min-height: 34px
  font-size: 12.5px
  color: var(--el-text-color-secondary)
  .el-icon
    font-size: 15px
.scope-switch
  display inline-flex
  align-items center
  height 34px
  padding 3px
  border 1px solid var(--el-border-color)
  border-radius 9px
  background var(--el-bg-color-overlay)
  flex-shrink 0
  margin-left auto
  gap 3px
.scope-switch-btn
  display inline-flex
  align-items center
  gap 5px
  height 28px
  padding 0 11px
  border none
  border-radius 6px
  background transparent
  color var(--el-text-color-secondary)
  font-size 12.5px
  font-weight 500
  cursor pointer
  transition background 0.15s, color 0.15s, box-shadow 0.15s
  &:hover
    color var(--el-text-color-primary)
    background var(--el-fill-color-light)
  &.is-active
    background var(--el-color-primary)
    color #fff
    box-shadow 0 2px 6px rgba(59, 130, 246, 0.32)
    .scope-count
      background rgba(255, 255, 255, 0.22)
      color #fff
.scope-label
  white-space nowrap
.scope-count
  flex-shrink 0
  min-width 18px
  height 17px
  padding 0 5px
  border-radius 9px
  background var(--el-fill-color)
  color var(--el-text-color-secondary)
  font-size 10.5px
  line-height 17px
  text-align center
.app-sidebar .app-brand
  padding: 2px 4px 8px
.app-main
  flex: 1
  min-width: 0
  padding: 14px 18px 0
  transition: padding-right 0.25s ease
.app-main.detail-open
  padding-right: 438px
.content-topbar
  display: flex
  align-items: center
  gap: 10px
  padding: 8px 10px
  border: 1px solid var(--el-border-color-lighter)
  border-radius: 16px
  background: var(--el-bg-color-overlay)
  box-shadow: 0 10px 28px rgba(0, 0, 0, 0.16)
  .search-input
    flex: 1
    min-width: 0
  .header-tool
    flex: none
    width: 34px
    height: 34px
    margin: 0
    padding: 0
    border-radius: 10px
    border-color: transparent
    background: var(--el-fill-color-light)
    color: var(--el-text-color-regular)
    font-size: 16px
  .header-tool:hover
    border-color: var(--el-border-color-light)
    background: var(--el-fill-color-dark)
    color: var(--el-color-primary)
  .header-tool.el-button--primary
    color: #9dc0ff
    background: rgba(59, 130, 246, 0.15)
  .header-tool.el-button--primary:hover
    color: #ffffff
    background: linear-gradient(180deg, #3f86ff, #2f6bdd)
  .sort-select
    flex: none
    width: 170px
  .el-select__wrapper
    min-height: 34px
    border-radius: 10px
    border: 1px solid transparent
    background: var(--el-fill-color-light)
    box-shadow: none
    font-size: 12px
  .el-select__wrapper:hover
    border-color: var(--el-border-color-light)

.app-brand
  display: flex
  align-items: center
  gap: 8px
  width: 100%
  padding: 0 2px
  overflow: hidden
  text-align: left
  .app-brand-logo
    flex: none
    width: 30px
    height: 30px
    padding: 4px
    border-radius: 9px
    object-fit: contain
    background: rgba(59, 130, 246, 0.14)
  .app-brand-text
    display: flex
    flex-direction: column
    overflow: hidden
    line-height: 1.15
  .app-brand-title
    overflow: hidden
    font-size: 13px
    font-weight: 700
    color: var(--el-text-color-primary)
    white-space: nowrap
    text-overflow: ellipsis
  .app-brand-sub
    font-size: 10px
    letter-spacing: 0.04em
    color: var(--el-text-color-secondary)
    white-space: nowrap

@media (max-width: 1180px)
  .app-brand-text
    display: none

.search-input,
.function-button
  width: 100%
.search-input
  .el-input__wrapper
    height: 34px
    padding: 0 14px
    border-radius: 999px
    border: 1px solid var(--el-border-color-lighter)
    background: var(--el-fill-color-light)
    box-shadow: none
  .el-input__wrapper:hover
    border-color: var(--el-border-color)
  .el-input__wrapper.is-focus
    border-color: var(--el-color-primary)
    box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.18)
  .el-input__inner
    font-size: 13px
.autocomplete-value
  margin-left: 2em
  float: right

// search-input sort-select
.el-autocomplete-suggestion__wrap, .el-select-dropdown__wrap
  max-height: 490px!important

.book-tag-edit-cascader-popper
  .el-cascader-menu__wrap.el-scrollbar__wrap
    height: 340px

.pagination-bar
  margin: 6px 0 4px
  justify-content: center
  .el-pagination
    .btn-prev, .btn-next, .el-pager li
      min-width: 26px
      height: 26px
      margin: 0 3px
      border-radius: 8px
      background: var(--el-fill-color-light)
      color: var(--el-text-color-regular)
      font-size: 12px
      line-height: 26px
    .el-pager li.is-active
      background: linear-gradient(180deg, #3f86ff, #2f6bdd)
      color: #ffffff
    .el-select__wrapper
      min-height: 26px
      border-radius: 8px
      background: var(--el-fill-color-light)
      box-shadow: none
  .el-pagination--small .el-select
    width: 110px
    .el-select__wrapper
      text-align: center

.book-card-area
  overflow-x: auto
  justify-content: center
  margin-top: 6px
  .book-card-list
    height: calc(100vh - 96px)
    display: flex
    flex-wrap: wrap
    justify-content: center
    align-content: flex-start

.book-card-frame
  min-width: 234px
  min-height: 348px
  display: inline-block
  outline: none

.collection-book-card-list
  display: flex
  flex-wrap: wrap
  justify-content: center
  align-content: flex-start

.open-collection-title
  margin: 0 4px
.collection-edit-button
  margin-bottom: 2px


.mx-menu-ghost-host
  z-index: 5000!important
.mx-context-menu
  background-color: var(--el-fill-color-extra-light)!important
  .mx-context-menu-item:hover
    background-color: var(--el-fill-color-dark)
    color: var(--el-text-color-regular)
  .mx-context-menu-item
    padding: 6px
    color: var(--el-text-color-regular)

html.light
  color-scheme: light
  background-color: #eef2f9
  background-image: radial-gradient(1200px 560px at 8% -14%, rgba(59, 130, 246, 0.10), transparent 62%), linear-gradient(180deg, #f6f9fd 0%, #eef2f9 55%, #e9eef7 100%)
  background-attachment: fixed
  --el-color-primary: #3b82f6
  --el-color-primary-light-3: #6ba0f8
  --el-color-primary-light-5: #9dc0ff
  --el-color-primary-light-7: #cfe0ff
  --el-color-primary-light-8: #e1ecff
  --el-color-primary-light-9: #eef4ff
  --el-color-primary-dark-2: #2f6bdd
  --el-bg-color: #ffffff
  --el-bg-color-page: #eef2f9
  --el-bg-color-overlay: #ffffff
  --el-text-color-primary: #1c2a44
  --el-text-color-regular: #41536f
  --el-text-color-secondary: #6b7c96
  --el-text-color-placeholder: #9aa8bd
  --el-text-color-disabled: #b3bfd0
  --el-border-color: #d7e0ee
  --el-border-color-light: #e2e8f3
  --el-border-color-lighter: #eaeff7
  --el-border-color-extra-light: #f1f5fa
  --el-border-color-dark: #c3cfdf
  --el-border-color-darker: #adbbcf
  --el-fill-color: #eef2f8
  --el-fill-color-light: #f2f5fa
  --el-fill-color-lighter: #f5f7fb
  --el-fill-color-extra-light: #f8fafd
  --el-fill-color-dark: #e6ecf5
  --el-fill-color-darker: #dbe3ef
  --el-fill-color-blank: #ffffff
  --el-mask-color: rgba(15, 28, 51, 0.40)
  --el-mask-color-extra-light: rgba(15, 28, 51, 0.16)
  --el-box-shadow-light: 0 10px 30px rgba(28, 45, 80, 0.10)
  --el-box-shadow: 0 16px 40px rgba(28, 45, 80, 0.14)
  --el-box-shadow-dark: 0 24px 60px rgba(28, 45, 80, 0.18)

  .app-sidebar
    background: linear-gradient(180deg, rgba(255, 255, 255, 0.96), rgba(243, 247, 252, 0.99))
    border-right: 1px solid rgba(59, 130, 246, 0.15)
  .sidebar-subgroup
    border-left-color: rgba(59, 130, 246, 0.20)
  .content-topbar
    box-shadow: 0 10px 26px rgba(28, 45, 80, 0.08)
  .book-card
    box-shadow: 0 8px 20px rgba(28, 45, 80, 0.08)
  .book-card-frame:hover .book-card, .book-card-frame:focus .book-card
    box-shadow: 0 16px 30px rgba(28, 45, 80, 0.16), 0 0 0 1px rgba(59, 130, 246, 0.25)
  .el-dialog:not(.is-fullscreen)
    border: 1px solid var(--el-border-color-light)
    background: linear-gradient(180deg, #ffffff 0%, #f8fafd 100%)
    box-shadow: 0 30px 70px rgba(28, 45, 80, 0.18)
  .el-dialog__header
    padding: 18px 22px 10px
  .el-dialog__title
    font-weight: 600
    color: var(--el-text-color-primary)
  .el-dialog__body
    padding: 6px 22px 20px
  .el-drawer
    background: linear-gradient(180deg, #ffffff 0%, #f7fafd 100%)
    border-left: 1px solid var(--el-border-color-light)
  .el-drawer.ltr
    border-left: none
    border-right: 1px solid var(--el-border-color-light)
  .el-message-box
    border: 1px solid var(--el-border-color-light)
    background: linear-gradient(180deg, #ffffff 0%, #f8fafd 100%)
  .el-dialog.dialog-detail
    border-left: 1px solid var(--el-border-color-light)
    background: linear-gradient(180deg, #ffffff 0%, #f7fafd 100%)
    box-shadow: -20px 0 50px rgba(28, 45, 80, 0.16)
  ::-webkit-scrollbar
    width: 10px
    height: 10px
  ::-webkit-scrollbar-track
    background: transparent
  ::-webkit-scrollbar-thumb
    border: 2px solid transparent
    border-radius: 999px
    background-color: rgba(91, 124, 178, 0.28)
    background-clip: content-box
  ::-webkit-scrollbar-thumb:hover
    background-color: rgba(91, 124, 178, 0.45)
    background-clip: content-box

html.exhentai
  color-scheme: dark
  background-color: #060b18
  background-image: radial-gradient(1200px 560px at 8% -14%, rgba(46, 99, 255, 0.26), transparent 62%), radial-gradient(900px 460px at 92% -6%, rgba(72, 170, 255, 0.12), transparent 58%), linear-gradient(180deg, #080e1d 0%, #060b18 45%, #05080f 100%)
  background-attachment: fixed
  --el-color-primary: #3b82f6
  --el-color-primary-light-3: #5f96f8
  --el-color-primary-light-5: #82aefa
  --el-color-primary-light-7: #2b4270
  --el-color-primary-light-8: #1f3157
  --el-color-primary-light-9: #16233f
  --el-color-primary-dark-2: #2f6bdd
  --el-bg-color: #0c1528
  --el-bg-color-page: #060b18
  --el-bg-color-overlay: #0f1a30
  --el-text-color-primary: #e9f0fd
  --el-text-color-regular: #c2cfe5
  --el-text-color-secondary: #93a5c2
  --el-text-color-placeholder: #64789a
  --el-text-color-disabled: #485973
  --el-border-color: rgba(122, 160, 255, 0.20)
  --el-border-color-light: rgba(122, 160, 255, 0.15)
  --el-border-color-lighter: rgba(122, 160, 255, 0.10)
  --el-border-color-extra-light: rgba(122, 160, 255, 0.07)
  --el-border-color-dark: rgba(122, 160, 255, 0.26)
  --el-border-color-darker: rgba(122, 160, 255, 0.32)
  --el-fill-color: #182644
  --el-fill-color-light: #132039
  --el-fill-color-lighter: #111c33
  --el-fill-color-extra-light: #0e1729
  --el-fill-color-dark: #1d2d4f
  --el-fill-color-darker: #24375c
  --el-fill-color-blank: #0c1528
  --el-color-warning-light-9: #2e2414
  --el-color-danger-light-9: #301a22
  --el-color-success-light-9: #0f2b23
  --el-color-info-light-9: #16203a
  --el-mask-color: rgba(3, 7, 16, 0.72)
  --el-mask-color-extra-light: rgba(3, 7, 16, 0.42)
  --el-box-shadow-light: 0 10px 30px rgba(0, 0, 0, 0.45)
  --el-box-shadow: 0 16px 44px rgba(0, 0, 0, 0.5)
  --el-box-shadow-dark: 0 24px 64px rgba(0, 0, 0, 0.6)

html.e-hentai
  background-color: #e2e0d2
  --el-bg-color: #e2e0d2
  --el-bg-color-overlay: #e2e0d2
  --el-color-primary: #521613
  --el-color-primary-light-3: #eebe77
  --el-color-primary-light-5: #9d702e
  --el-color-primary-light-7: #f8e3c5
  --el-color-primary-light-8: #faecd8
  --el-color-primary-light-9: #fdf6ec
  --el-color-primary-dark-2: #b88230
  --el-fill-color-light: #edebe0
  --el-fill-color-extra-light: #edebe0
  --el-fill-color-dark: #fefcf4
  --el-fill-color-blank: #e2e0d2
  --el-border-color: #919191

html.nhentai
  background-color: #0d0d0d
  --el-bg-color: #0d0d0d
  --el-bg-color-overlay: #0d0d0d
  --el-color-primary: #d54255
  --el-color-primary-light-3: #b25252
  --el-color-primary-light-5: #854040
  --el-color-primary-light-7: #582e2e
  --el-color-primary-light-8: #412626
  --el-color-primary-light-9: #493333
  --el-color-primary-dark-2: #f78989
  --el-color-warning-light-9: #433827
  --el-color-danger-light-9: #493333
  --el-color-success-light-9: #303927
  --el-color-info-light-9: #383838
  --el-fill-color-light: #1f1f1f
  --el-fill-color-extra-light: #1f1f1f
  --el-fill-color-dark: #666666
  --el-border-color: #6e6e6e

// ---------- shared surfaces ----------
.el-dialog
  border-radius: 16px
  overflow: hidden

html.exhentai
  .el-dialog:not(.is-fullscreen)
    border: 1px solid var(--el-border-color-light)
    background: linear-gradient(180deg, #101c35 0%, #0b1426 100%)
    box-shadow: 0 30px 80px rgba(0, 0, 0, 0.55)
  .el-dialog__header
    padding: 18px 22px 10px
  .el-dialog__title
    font-weight: 600
    color: var(--el-text-color-primary)
  .el-dialog__body
    padding: 6px 22px 20px
  .el-drawer
    background: linear-gradient(180deg, #0f1a30 0%, #0a1223 100%)
    border-left: 1px solid var(--el-border-color-lighter)
  .el-drawer.ltr
    border-left: none
    border-right: 1px solid var(--el-border-color-lighter)
  .el-drawer__header
    margin-bottom: 8px
    font-weight: 600
    color: var(--el-text-color-primary)
  .el-message-box
    border: 1px solid var(--el-border-color-light)
    border-radius: 14px
    background: linear-gradient(180deg, #101c35 0%, #0b1426 100%)
  .el-popper
    border-radius: 12px
  ::-webkit-scrollbar
    width: 10px
    height: 10px
  ::-webkit-scrollbar-track
    background: transparent
  ::-webkit-scrollbar-thumb
    border: 2px solid transparent
    border-radius: 999px
    background-color: rgba(122, 160, 255, 0.24)
    background-clip: content-box
  ::-webkit-scrollbar-thumb:hover
    background-color: rgba(122, 160, 255, 0.42)
    background-clip: content-box
</style>
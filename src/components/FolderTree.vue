<template>
  <el-drawer v-model="sideVisibleFolderTree"
    :title="$t('m.folderTree')"
    direction="ltr"
    :size="setting.folderTreeWidth ? setting.folderTreeWidth : 320"
    modal-class="side-tree-modal"
  >
    <el-input
      class="folder-search"
      v-model="treeFilterText"
      clearable
      :placeholder="$t('m.search')"
    ></el-input>
    <div class="folder-crumb">
      <button class="folder-crumb-item" @click="goRoot">{{ $t('m.all') }}</button>
      <template v-for="(node, index) in trail" :key="node.folderPath || node.label">
        <span class="folder-crumb-sep">/</span>
        <button class="folder-crumb-item" @click="goToLevel(index)">{{ node.label }}</button>
      </template>
    </div>
    <div class="folder-level">
      <button v-if="currentFolder" class="folder-node-row folder-back" @click="goUp">
        <el-icon><component :is="ArrowLeft" /></el-icon>
        <span class="folder-node-label">{{ $t('m.backToParent') }}</span>
      </button>
      <button
        v-for="node in filteredChildren"
        :key="node.folderPath || node.label"
        class="folder-node-row"
        @click="handleNodeClick(node)"
      >
        <el-icon class="folder-node-icon">
          <component :is="hasChildren(node) ? FolderOpened : Document" />
        </el-icon>
        <span class="folder-node-label" :title="node.label">{{ node.label }}</span>
        <span class="folder-node-count">{{ node.count }}</span>
        <el-icon v-if="hasChildren(node)" class="folder-node-arrow"><component :is="ArrowRight" /></el-icon>
      </button>
      <p v-if="!filteredChildren.length" class="folder-empty">{{ $t('m.noSubfolder') }}</p>
    </div>
  </el-drawer>
</template>

<script setup>
import { ref, computed, watch } from 'vue'
import { ArrowLeft, ArrowRight, FolderOpened, Document } from '@element-plus/icons-vue'

import { storeToRefs } from 'pinia'
import { useAppStore } from '../pinia.js'
const appStore = useAppStore()
const { setting, bookList, pathSep, folderTreeData } = storeToRefs(appStore)

const emit = defineEmits(['chunkList'])

const sideVisibleFolderTree = ref(false)
const currentFolder = ref(null)
const trail = ref([])
const treeFilterText = ref('')

const openFolderTree = () => {
  sideVisibleFolderTree.value = !sideVisibleFolderTree.value
  if (sideVisibleFolderTree.value && _.isEmpty(folderTreeData.value)) {
    geneFolderTree()
  }
}
const geneFolderTree = async () => {
  const bList = _.filter(bookList.value, book => !book.isCollection)
  const filePathList = bList.map(book => book.filepath)
  const tree = await ipcRenderer.invoke('get-folder-tree', filePathList)
  folderTreeData.value = decorateFolderTree(tree, bList)
  currentFolder.value = null
  trail.value = []
}
const decorateFolderTree = (tree, bList) => {
  const libraryDepth = setting.value.library.split(pathSep.value).length
  const dirBookCount = {}
  for (const book of bList) {
    const normalizedPath = book.filepath.replace(/[\\/]+$/, '')
    const lastSepIndex = Math.max(normalizedPath.lastIndexOf('/'), normalizedPath.lastIndexOf('\\'))
    if (lastSepIndex <= 0) continue
    const relativeDir = normalizedPath.slice(0, lastSepIndex).split(pathSep.value).slice(libraryDepth).join(pathSep.value)
    dirBookCount[relativeDir] = (dirBookCount[relativeDir] || 0) + 1
  }
  const decorate = (nodes) => nodes.map(node => {
    const children = node.children ? decorate(node.children) : []
    const count = (dirBookCount[node.folderPath] || 0) + children.reduce((sum, child) => sum + child.count, 0)
    const decoratedNode = { ...node, count }
    if (node.children) decoratedNode.children = children
    return decoratedNode
  }).sort((a, b) => b.count - a.count || a.label.localeCompare(b.label))
  return decorate(tree)
}

const hasChildren = (node) => !!(node.children && node.children.length)
const levelChildren = computed(() => {
  if (currentFolder.value) return currentFolder.value.children || []
  return folderTreeData.value || []
})
const filteredChildren = computed(() => {
  const keyword = treeFilterText.value.trim()
  if (!keyword) return levelChildren.value
  return levelChildren.value.filter(node => node.label.includes(keyword))
})
const applyFolder = (node) => {
  if (node && node.folderPath) {
    const clickLibraryPath = setting.value.library + pathSep.value + node.folderPath + pathSep.value
    bookList.value.map(book => book.folderHide = !book.filepath.startsWith(clickLibraryPath))
  } else {
    bookList.value.map(book => book.folderHide = false)
  }
  emit('chunkList')
}
const handleNodeClick = (node) => {
  applyFolder(node)
  if (hasChildren(node)) {
    trail.value = [...trail.value, node]
    currentFolder.value = node
  }
}
const goUp = () => {
  trail.value = trail.value.slice(0, -1)
  currentFolder.value = trail.value.length ? trail.value[trail.value.length - 1] : null
  applyFolder(currentFolder.value)
}
const goToLevel = (index) => {
  trail.value = trail.value.slice(0, index + 1)
  currentFolder.value = trail.value[index]
  applyFolder(currentFolder.value)
}
const goRoot = () => {
  trail.value = []
  currentFolder.value = null
  applyFolder(null)
}

watch(sideVisibleFolderTree, (visible) => {
  if (visible) treeFilterText.value = ''
})

const resetSelect = () => {
  trail.value = []
  currentFolder.value = null
  applyFolder(null)
}

defineExpose({
  sideVisibleFolderTree,
  openFolderTree,
  geneFolderTree,
  resetSelect
})
</script>

<style lang="stylus">
.side-tree-modal
  background-color: var(--el-mask-color-extra-light)
  .el-drawer__body
    padding-top: 0
  .folder-search
    margin-bottom: 10px
  .folder-crumb
    display: flex
    flex-wrap: wrap
    align-items: center
    gap: 2px
    margin-bottom: 10px
  .folder-crumb-item
    padding: 2px 6px
    border: none
    border-radius: 6px
    background: transparent
    color: var(--el-color-primary)
    font-size: 12px
    cursor: pointer
  .folder-crumb-item:hover
    background: rgba(59, 130, 246, 0.14)
  .folder-crumb-sep
    color: var(--el-text-color-secondary)
    font-size: 12px
  .folder-level
    display: flex
    flex-direction: column
    gap: 4px
  .folder-node-row
    display: flex
    align-items: center
    gap: 8px
    width: 100%
    height: 36px
    padding: 0 10px
    border: none
    border-radius: 9px
    background: transparent
    color: var(--el-text-color-regular)
    font-size: 13px
    text-align: left
    cursor: pointer
    transition: background 0.15s ease, color 0.15s ease
  .folder-node-row:hover
    background: rgba(59, 130, 246, 0.12)
    color: var(--el-color-primary)
  .folder-node-icon
    flex: none
    font-size: 15px
    color: var(--el-text-color-secondary)
  .folder-node-row:hover .folder-node-icon
    color: var(--el-color-primary)
  .folder-node-label
    flex: 1
    min-width: 0
    overflow: hidden
    white-space: nowrap
    text-overflow: ellipsis
  .folder-node-count
    flex: none
    min-width: 22px
    height: 18px
    padding: 0 6px
    border-radius: 999px
    background: rgba(59, 130, 246, 0.16)
    color: var(--el-color-primary)
    font-size: 11px
    line-height: 18px
    text-align: center
  .folder-node-arrow
    flex: none
    font-size: 13px
    color: var(--el-text-color-secondary)
  .folder-back
    color: var(--el-text-color-secondary)
  .folder-empty
    margin: 16px 0
    color: var(--el-text-color-secondary)
    font-size: 12px
    text-align: center
</style>

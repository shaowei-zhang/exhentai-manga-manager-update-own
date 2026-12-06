<template>
  <el-dialog v-model="dialogVisibleEhSearch"
    width="60vw"
    :title="$t('m.search')"
    destroy-on-close
    class="dialog-search"
  >
    <el-form :inline="true">
      <el-form-item>
        <el-input
          v-model="searchStringDialog"
          @keyup.enter="getBookListFromWeb(bookDetail.hash.toUpperCase(), searchStringDialog, searchTypeDialog, bookDetail.filepath)"
          class="search-input"
        >
          <template #append>
            <el-select class="search-type-select" v-model="searchTypeDialog">
              <el-option v-for="searchType in searchTypeList" :key="searchType.value" :label="searchType.label" :value="searchType.value" />
            </el-select>
          </template>
        </el-input>
      </el-form-item>
      <el-form-item>
        <el-button
          type="primary" plain :icon="Search32Filled"
          @click="getBookListFromWeb(bookDetail.hash.toUpperCase(), searchStringDialog, searchTypeDialog, bookDetail.filepath)"
        />
      </el-form-item>
      <el-form-item>
        <el-button
          type="primary" plain :icon="Link"
          @click="redirectSearch(bookDetail.hash.toUpperCase(), searchStringDialog, searchTypeDialog)"
        />
      </el-form-item>
    </el-form>
    <div v-loading="searchResultLoading">
      <div class="search-result" v-if="ehSearchResultList.length > 0">
        <p
          v-for="result in ehSearchResultList"
          :key="result.url"
          @click="resolveSearchResult(bookDetail.id, result.url, result.type)"
          class="search-result-ind"
        >{{result.title}}</p>
      </div>
      <el-empty v-else :description="$t('m.noResults')" :image-size="100" />
    </div>
  </el-dialog>
</template>

<script setup>
import { ref } from 'vue'
import { useI18n } from 'vue-i18n'
import { ElMessage } from 'element-plus'
import { Search32Filled } from '@vicons/fluent'
import { Link } from '@element-plus/icons-vue'
import he from 'he'

import { storeToRefs } from 'pinia'
import { useAppStore } from '../pinia.js'
const appStore = useAppStore()
const {
  searchTypeList, categoryOption,
  setting, bookList, serviceAvailable,
  cookie, tag2cat
} = storeToRefs(appStore)
const { printMessage, returnTrimFileName, saveBook } = appStore

const { t } = useI18n()

const dialogVisibleEhSearch = ref(false)
const searchResultLoading = ref(false)
const searchStringDialog = ref('')
const searchTypeDialog = ref('')
const ehSearchResultList = ref([])
const bookDetail = ref({})

const openSearchDialog = (book, server) => {
  if (!searchTypeDialog.value) searchTypeDialog.value = setting.value.defaultScraper || 'exhentai'
  dialogVisibleEhSearch.value = true
  bookDetail.value = _.cloneDeep(book)
  if (server) searchTypeDialog.value = server
  ehSearchResultList.value = []
  searchStringDialog.value = returnTrimFileName(bookDetail.value)
  getBookListFromWeb(bookDetail.value.hash.toUpperCase(), searchStringDialog.value, searchTypeDialog.value, bookDetail.value.filepath)
}



const resolveSearchResult = (bookId, url, type) => {
  const book = _.find(bookList.value, {id: bookId})
  if (type === 'hentag') {
    book.url = url
    getBookInfoFromHentag(book)
  } else if (type === 'e-hentai') {
    book.url = url
    getBookInfoFromEh(book)
  }
  dialogVisibleEhSearch.value = false
}
const getBookInfoFromHentag = async (book) => {
  const data = await fetch(`https://hentag.com/public/api/vault/${book.url.slice(25)}`).then(res => res.json())
  const tags = {}
  data.language === 11 ? tags['language'] = ['chinese','translated'] : ''
  data.parodies.length > 0 ? tags['parody'] = data.parodies.map(parody => parody.name) : ''
  data.characters.length > 0 ? tags['character'] = data.characters.map(character => character.name) : ''
  data.circles.length > 0 ? tags['group'] = data.circles.map(circle => circle.name) : ''
  data.artists.length > 0 ? tags['artist'] = data.artists.map(artist => artist.name) : ''
  data.maleTags.length > 0 ? tags['male'] = data.maleTags.map(maleTag => maleTag.name) : ''
  data.femaleTags.length > 0 ? tags['female'] = data.femaleTags.map(femaleTag => femaleTag.name) : ''
  if (data.otherTags.length > 0) {
    data.otherTags.forEach(({ name }) => {
      const cat = tag2cat.value[name]
      if (cat) {
        if (tags[cat]) {
          tags[cat].push(name)
        } else {
          tags[cat] = [name]
        }
      } else {
        if (tags['misc']) {
          tags['misc'].push(name)
        } else {
          tags['misc'] = [name]
        }
      }
    })
  }
  _.assign(book, {
    title: data.title,
    posted: Math.floor(data.createdAt / 1000),
    category: categoryOption.value[data.category - 1],
    tags
  })
  book.status = 'tagged'
  await saveBook(book)
}
const getBookInfoFromEh = async (book) => {
  const match = /(\d+)\/([a-z0-9]+)/.exec(book.url)
  const res = await ipcRenderer.invoke('post-data-ex', {
    url: 'https://api.e-hentai.org/api.php',
    data: {
      'method': 'gdata',
      'gidlist': [
          [+match[1], match[2]]
      ],
      'namespace': 1
    }
  })
  try {
    _.assign(
      book,
      _.pick(JSON.parse(res).gmetadata[0], ['tags', 'title', 'title_jpn', 'filecount', 'rating', 'posted', 'filesize', 'category']),
    )
    book.posted = +book.posted
    book.filecount = +book.filecount
    book.rating = +book.rating
    book.title = he.decode(book.title)
    book.title_jpn = he.decode(book.title_jpn)
    const tagObject = _.groupBy(book.tags, tag => {
      const result = /(.+):/.exec(tag)
      if (result) {
        return /(.+):/.exec(tag)[1]
      } else {
        return 'misc'
      }
    })
    _.forIn(tagObject, (arr, key) => {
      tagObject[key] = arr.map(tag => {
        const result = /:(.+)$/.exec(tag)
        if (result) {
          return /:(.+)$/.exec(tag)[1]
        } else {
          return tag
        }
      })
    })
    book.tags = tagObject
    book.status = 'tagged'
    await saveBook(book)
  } catch (e) {
    console.log(e)
    if (_.includes(res, 'Your IP address has been')) {
      book.status = 'non-tag'
      printMessage('error', t('c.ipBanned'))
      await saveBook(book)
      serviceAvailable.value = false
    } else {
      book.status = 'tag-failed'
      printMessage('error', t('c.getMetadataFailed'))
      await saveBook(book)
    }
  }
}
const getBookInfo = (book) => {
  if (book.url.startsWith('https://hentag.com')) {
    getBookInfoFromHentag(book)
  } else if (book.url.includes('exhentai') || book.url.includes('e-hentai')) {
    getBookInfoFromEh(book)
  }
}
const getBooksMetadata = async (bookList, gap, callback) => {
  const server = setting.value.defaultScraper || 'exhentai'
  serviceAvailable.value = true
  const timer = ms => new Promise(res => setTimeout(res, ms))
  const messageInstance = ElMessage({
    message: t('c.gettingMetadata'),
    type: 'success',
    duration: 0,
    showClose: true,
    onClose: () => {
      serviceAvailable.value = false
    }
  })
  for (let i = 0; i < bookList.length; i++) {
    ipcRenderer.invoke('set-progress-bar', (i + 1) / bookList.length)
    const book = bookList[i]
    try {
      if (serviceAvailable.value) {
        if (!book.url) {
          const resultList = await getBookListFromWeb(
            book.hash.toUpperCase(),
            returnTrimFileName(book),
            server,
            book.filepath
          )
          resolveSearchResult(book.id, resultList[0].url, resultList[0].type)
        } else {
          getBookInfo(book)
        }
        await timer(gap)
      }
    } catch (error) {
      book.status = 'tag-failed'
      await saveBook(book)
      console.error(error)
    }
  }
  messageInstance.close()
  ipcRenderer.invoke('set-progress-bar', -1)
  printMessage('success', t('c.getMetadataComplete'))
  if (callback) callback()
}

const getBookListFromWeb = async (bookHash, title, server = 'e-hentai', bookPath = '') => {
  let resultList = []
  searchResultLoading.value = true
  if (server === 'e-hentai') {
    resultList = await fetch(`https://e-hentai.org/?f_shash=${bookHash}&fs_similar=on&fs_exp=on&f_cats=161`)
    .then(res => res.text())
    .then(res => {
      return resolveEhentaiResult(res)
    })
  } else if (server === 'exhentai') {
    resultList = await ipcRenderer.invoke('get-ex-webpage', {
      url: `https://exhentai.org/?f_shash=${bookHash}&fs_similar=on&fs_exp=on&f_cats=161`,
      cookie: cookie.value
    })
    .then(res => {
      return resolveEhentaiResult(res)
    })
  } else if (server === 'e-search') {
    resultList = await fetch(`https://e-hentai.org/?f_search=${encodeURI(title)}&f_cats=161`)
    .then(res => res.text())
    .then(res => {
      return resolveEhentaiResult(res)
    })
  } else if (server === 'exsearch') {
    resultList = await ipcRenderer.invoke('get-ex-webpage', {
      url: `https://exhentai.org/?f_search=${encodeURI(title)}&f_cats=161`,
      cookie: cookie.value
    })
    .then(res => {
      return resolveEhentaiResult(res)
    })
  } else if (server === 'hentag') {
    resultList = await fetch(`https://hentag.com/public/api/vault-search?t=${encodeURI(title)}`)
    .then(res => res.json())
    .then(res => {
      return resolveHentagResult(res)
    })
  } else if (server === '.ehviewer') {
    const ehviewerData = await ipcRenderer.invoke('get-ehviewer-data', bookPath)

    ehSearchResultList.value = []
    if (ehviewerData) {
      resultList = [{
        title,
        url: `https://exhentai.org/g/${ehviewerData.gid}/${ehviewerData.token}/`,
        type: 'e-hentai'
      }]
      ehSearchResultList.value = resultList
    }
  }
  searchResultLoading.value = false
  return resultList
}

const redirectSearch = (bookHash, title, server = 'e-hentai') => {
  let url
  switch (server) {
    case 'e-hentai':
      url = `https://e-hentai.org/?f_shash=${bookHash}&fs_similar=on&fs_exp=on&f_cats=161`
      break
    case 'exhentai':
      url = `https://exhentai.org/?f_shash=${bookHash}&fs_similar=on&fs_exp=on&f_cats=161`
      break
    case 'e-search':
      url = `https://e-hentai.org/?f_search=${encodeURI(title)}&f_cats=161`
      break
    case '.ehviewer':
    case 'exsearch':
      url = `https://exhentai.org/?f_search=${encodeURI(title)}&f_cats=161`
      break
    case 'hentag':
      url = `https://hentag.com/?t=${encodeURI(title)}`
      break
  }
  ipcRenderer.invoke('open-url', url)
}

const resolveEhentaiResult = (htmlString) => {
  try {
    const resultNodes = new DOMParser().parseFromString(htmlString, 'text/html').querySelectorAll('.gl3c.glname')
    ehSearchResultList.value = []
    resultNodes.forEach((node) => {
      ehSearchResultList.value.push({
        title: node.querySelector('.glink').innerHTML,
        url: node.querySelector('a').getAttribute('href'),
        type: 'e-hentai'
      })
    })
    return ehSearchResultList.value
  } catch (e) {
    console.log(e)
    if (htmlString.includes('Your IP address has been')) {
      serviceAvailable.value = false
      printMessage('error', t('c.ipBanned'))
    } else {
      printMessage('error', t('c.getMetadataFailed'))
    }
  }
}

const resolveHentagResult = (data) => {
  const resultList = data.works.slice(0, 30)
  ehSearchResultList.value = []
  resultList.forEach((result) => {
    const findExUrl = result.locations.find((location) => location.startsWith('https://exhentai.org'))
    if (findExUrl) {
      ehSearchResultList.value.push({
        title: result.title,
        url: findExUrl,
        type: 'e-hentai'
      })
    } else {
      ehSearchResultList.value.push({
        title: result.title,
        url: `https://hentag.com/vault/${result.id}`,
        type: 'hentag'
      })
    }
  })
  return ehSearchResultList.value
}

const wnacgCategoryMap = {
  '同人誌': 'Doujinshi',
  '同人志': 'Doujinshi',
  '單行本': 'Manga',
  '单行本': 'Manga',
  '畫集': 'Artist CG',
  '画集': 'Artist CG',
  '遊戲CG': 'Game CG',
  '游戏CG': 'Game CG',
  '寫真': 'Cosplay',
  '写真': 'Cosplay',
  '圖片集': 'Image Set',
  '图片集': 'Image Set',
  'AI圖集': 'Image Set',
  'AI图集': 'Image Set',
  '非H': 'Non-H'
}
const resolveWnacgCategory = (raw) => {
  if (!raw) return ''
  if (wnacgCategoryMap[raw]) return wnacgCategoryMap[raw]
  if (/同人/.test(raw)) return 'Doujinshi'
  if (/單行本|单行本/.test(raw)) return 'Manga'
  if (/畫集|画集/.test(raw)) return 'Artist CG'
  if (/遊戲CG|游戏CG/.test(raw)) return 'Game CG'
  if (/寫真|写真|cosplay/i.test(raw)) return 'Cosplay'
  if (/AI圖集|AI图集|圖片集|图片集/.test(raw)) return 'Image Set'
  if (/非H/.test(raw)) return 'Non-H'
  return 'Misc'
}
const normalizeWnacgTitle = (str) => (str || '')
  .toLowerCase()
  .replace(/\[[^\]]*\]/g, ' ')
  .replace(/[（(][^）)]*[）)]/g, ' ')
  .replace(/\.(zip|rar|7z|cbr|cbz|pdf|epub)$/i, '')
  .replace(/[～ー—]/g, ' ')
  .replace(/[|｜│]/g, ' ')
  .replace(/[^\p{L}\p{N}]+/gu, ' ')
  .trim()

// 绅士漫画搜索关键词构造：只保留作品主标题，剔除作者/汉化/标注等噪音段
const WNACG_NOISE_TOKENS = new Set([
  '中国翻訳', '中国語', '漢化', '汉化', '中文', 'chinese', 'translated',
  'dl版', 'digital', '無修正', '无修正', 'ai翻訳', 'ai去碼', '疏碼',
  '未来数位中文版', '買動漫', '雑草',
])
const WNACG_NOISE_PATTERNS = [
  /[^\s]*(汉化组|漢化組|汉化|漢化)/g,
  /[^\s]*(个人汉化|個人翻譯|个人翻|个人翻译)/g,
  /无毒漢化組|无毒汉化组/g,
  /空気系/g,
  /最爱福瑞/g,
  /脸肿/g,
  /不咕鸟汉化/g,
  /鬼畜王汉化/g,
  /两面包夹/g,
  /不可視漢化/g,
  /無邪気漢化/g,
  /鼠湾汉化/g,
  /羅莎莉亞漢化/g,
  /篆儀通文書坊漢化/g,
  /心海汉化组/g,
  /鋼華團漢化組|钢华团汉化组/g,
  /兔司姬漢化組/g,
  /MingZ同学个人汉化/g,
  /空中貓個人製作/g,
  /路人骑士汉化组/g,
  /丧尸/g,
  /最愛大屁屁/g,
  /嗶咔嗶咔/g,
  /朔夜漢化/g,
]
const stripWnacgNoises = (raw) => {
  let s = (raw || '')
    .replace(/\.(zip|rar|7z|cbr|cbz|pdf|epub)(?:\.(zip|rar|7z|cbr|cbz))*$/i, '')
    // 剥所有 [...]、[...] 里允许嵌套
    .replace(/\[[^\[\]]*\]/g, ' ')
    // 剥所有 ( ... ) 和 （ ... ）
    .replace(/[（(][^（()）)]*[）)]/g, ' ')
    // 剥直角引号 「 ... 」 『 ... 』
    .replace(/[「『][^「』」]*[」』]/g, ' ')
  WNACG_NOISE_PATTERNS.forEach(re => { s = s.replace(re, ' ') })
  // 剥掉尾部/头部的噪音词（独立 token）
  const tokens = s.split(/[\s～｜|_\-・]+/).filter(Boolean)
  const kept = tokens.filter(t => !WNACG_NOISE_TOKENS.has(t.toLowerCase()))
  s = kept.join(' ')
  // 最终分隔符归一：全角/特殊 → 普通半角空格
  s = s.replace(/[～ー—]/g, ' ')
  s = s.replace(/[|｜│]/g, ' ')
  s = s.replace(/[（(]/g, ' ')
  s = s.replace(/[）)]/g, ' ')
  s = s.replace(/[「『]/g, ' ')
  s = s.replace(/[」』]/g, ' ')
  s = s.replace(/[_\-·・~]/g, ' ')
  s = s.replace(/\s+/g, ' ').trim()
  return s
}
const buildWnacgKeywordCandidates = (raw) => {
  const base = stripWnacgNoises(raw)
  const push = (arr, s) => {
    s = (s || '').trim()
    if (s && s.length >= 2 && arr.indexOf(s) < 0) arr.push(s)
  }
  const result = []
  // 1. 完整版（已清洗分隔符 + 无噪音）
  push(result, base)
  const tokens = base.split(/\s+/).filter(t => t.length >= 2)
  // 2. 第一个空格前的 token —— 很多作品在第一个空格处就是完整标题
  if (tokens[0]) push(result, tokens[0])
  // 3. 最后一个 token —— 当开头是「作者 标题」模式时，最后一个往往是标题
  if (tokens.length >= 2) push(result, tokens[tokens.length - 1])
  // 4. 最长的单个 token（处理标题内嵌空格时）
  if (tokens.length > 1) {
    const longest = tokens.slice().sort((a, b) => b.length - a.length)[0]
    push(result, longest)
  }
  // 5. 相邻两 token 的组合（1+2、2+3...）—— 处理「寝ている妹 弄る兄」这类
  for (let i = 0; i + 1 < tokens.length; i++) {
    push(result, `${tokens[i]} ${tokens[i + 1]}`)
  }
  // 6. 去掉开头第一个 [...] 后的原始串（兜底）
  const fallback = (raw || '')
    .replace(/^\s*\[[^\]]*\]\s*/, '')
    .replace(/\.(zip|rar|7z|cbr|cbz|pdf|epub)(?:\.(zip|rar|7z|cbr|cbz))*$/i, '')
    .replace(/\s+/g, ' ')
    .trim()
  push(result, fallback)
  return result
}
const getWnacgHtml = (url) => ipcRenderer.invoke('get-wnacg-html', url)
const searchWnacgAlbum = async (keyword, minScore = 2) => {
  const html = await getWnacgHtml(`https://www.wnacg.com/search/?q=${encodeURIComponent(keyword)}`)
  if (!html) return null
  const doc = new DOMParser().parseFromString(html, 'text/html')
  const seen = new Set()
  const candidates = []
  doc.querySelectorAll('a[href*="photos-index-aid-"]').forEach(a => {
    const href = a.getAttribute('href') || ''
    const aid = (href.match(/photos-index-aid-(\d+)/) || [])[1]
    const text = a.textContent.trim()
    if (!aid || !text || seen.has(aid)) return
    seen.add(aid)
    candidates.push({ aid, title: text, url: `https://www.wnacg.com/photos-index-aid-${aid}.html` })
  })
  if (!candidates.length) return null
  const keywordNorm = normalizeWnacgTitle(keyword)
  const keywordWords = keywordNorm.split(' ').filter(word => word.length >= 2)
  const scored = candidates.map(candidate => {
    const titleNorm = normalizeWnacgTitle(candidate.title)
    let score = 0
    if (keywordNorm && titleNorm) {
      if (titleNorm === keywordNorm) score += 10
      else if (titleNorm.includes(keywordNorm) || keywordNorm.includes(titleNorm)) score += 5
      score += keywordWords.filter(word => titleNorm.includes(word)).length
    }
    return { ...candidate, score }
  })
  scored.sort((a, b) => b.score - a.score)
  const top = scored[0]
  if (!top || top.score < minScore) return null
  // 若前两名分数接近，进一步挑标题长度最接近关键词的那个（避免极短片段误匹配）
  if (scored.length >= 2 && Math.abs(scored[0].score - scored[1].score) <= 1) {
    const lenDiff = (s) => Math.abs(normalizeWnacgTitle(s.title).length - keywordNorm.length)
    const best = scored.slice(0, Math.min(3, scored.length)).sort((a, b) => lenDiff(a) - lenDiff(b))[0]
    return best
  }
  return top
}
const getBookInfoFromWnacg = async (book) => {
  const rawKeyword = returnTrimFileName(book)
  const candidates = buildWnacgKeywordCandidates(rawKeyword)
  let album = null
  let triedKeyword = ''
  for (const kw of candidates) {
    const found = await searchWnacgAlbum(kw)
    if (found) { album = found; triedKeyword = kw; break }
  }
  if (!album) throw new Error(`No wnacg search result (tried: ${candidates.join(' | ')})`)
  const html = await getWnacgHtml(album.url)
  if (!html) throw new Error('Empty wnacg album page')
  const doc = new DOMParser().parseFromString(html, 'text/html')
  const conn = doc.querySelector('.asTBcell.uwconn')
  let wnacgCategory = ''
  if (conn) {
    conn.querySelectorAll('label').forEach(label => {
      const text = label.textContent.trim()
      if (/^分[類类]/.test(text)) wnacgCategory = text.replace(/^分[類类][:：]?/, '').trim()
    })
  }
  const scrapedTags = [...doc.querySelectorAll('.addtags a.tagshow')]
    .map(a => a.textContent.trim())
    .filter(Boolean)
  const comments = [...doc.querySelectorAll('.pl_pv')].map((el, index) => {
    const metaText = (el.querySelector('.pl_pv_m')?.textContent || '').trim()
    return {
      id: `wnacg-${album.aid}-${index}`,
      author: (el.querySelector('.pl_pv_n')?.textContent || '').trim(),
      content: (el.querySelector('.pl_pv_c')?.textContent || '').trim(),
      score: (metaText.match(/\d+/g) || []).pop() || ''
    }
  }).filter(comment => comment.content)
  book.tags = book.tags || {}
  const addTag = (category, tag) => {
    if (!tag) return
    book.tags[category] = _.uniq([...(book.tags[category] || []), tag])
  }
  const titleSource = `${album.title || ''} ${returnTrimFileName(book)}`
  const firstBracket = (album.title || '').match(/^\s*\[([^\]]+)\]/)?.[1] || ''
  let artistFromTitle = ''
  let groupFromTitle = ''
  if (firstBracket && !/中国翻訳|中国語|漢化|汉化|中文|DL版|無修正|无修正|AI/i.test(firstBracket)) {
    const pair = /^(.+?)\s*[（(](.+?)[）)]$/.exec(firstBracket)
    if (pair) {
      groupFromTitle = pair[1].trim()
      artistFromTitle = pair[2].trim()
    } else {
      artistFromTitle = firstBracket.trim()
    }
  }
  if (artistFromTitle) addTag('artist', artistFromTitle)
  if (groupFromTitle) addTag('group', groupFromTitle)
  if (/中国翻訳|中国語|漢化|汉化|中文|chinese|translated/i.test(titleSource)) {
    addTag('language', 'chinese')
    addTag('language', 'translated')
  }
  const remainTags = []
  scrapedTags.forEach(tag => {
    if (tag === artistFromTitle || tag === groupFromTitle) return
    const mappedCategory = tag2cat.value[tag]
    if (mappedCategory && mappedCategory !== 'misc') {
      addTag(mappedCategory, tag)
      return
    }
    if (/^(中文|漢化|汉化|中国翻訳|中国語)$/i.test(tag)) {
      addTag('language', 'chinese')
      addTag('language', 'translated')
      return
    }
    remainTags.push(tag)
  })
  const scrapedSet = new Set(scrapedTags)
  book.tags.misc = _.uniq([
    ...(book.tags.misc || []).filter(tag => !scrapedSet.has(tag)),
    ...remainTags
  ])
  if (!book.tags.misc.length) delete book.tags.misc
  if (wnacgCategory) {
    book.category = resolveWnacgCategory(wnacgCategory)
  }
  book.url = album.url
  book.comments = comments
  book.status = 'tagged'
  await saveBook(book)
}
const getBooksMetadataWnacg = async (bookList, gap = 1500) => {
  const timer = ms => new Promise(res => setTimeout(res, ms))
  const messageInstance = ElMessage({
    message: t('c.gettingMetadata'),
    type: 'success',
    duration: 0,
    showClose: true
  })
  for (let i = 0; i < bookList.length; i++) {
    ipcRenderer.invoke('set-progress-bar', (i + 1) / bookList.length)
    const book = bookList[i]
    try {
      await getBookInfoFromWnacg(book)
    } catch (error) {
      book.status = 'tag-failed'
      await saveBook(book)
      console.error(error)
    }
    await timer(gap)
  }
  messageInstance.close()
  ipcRenderer.invoke('set-progress-bar', -1)
  printMessage('success', t('c.getMetadataComplete'))
}

defineExpose({
  dialogVisibleEhSearch,
  openSearchDialog,
  getBookInfo,
  getBooksMetadata,
  getBooksMetadataWnacg,
})

</script>

<style lang="stylus">
.dialog-search
  .el-form-item
    margin-right: 4px
  .search-input
    width: calc(60vw - 152px)
  .search-type-select
    width: 160px
  .search-result-ind
    cursor: pointer
    text-align: left
    margin: 8px 0
    padding: 4px 8px
    border-radius: 8px
  .search-result-ind:hover
    background-color: var(--el-fill-color-dark)
</style>
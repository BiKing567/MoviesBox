const sites = {
  TBYS: {
    name: '拖布影视',
    index: 0,
    defaultDomain: 'https://www.rainvi.com',
    searchUrl: '/index.php/vod/search/page/%s/wd/%s.html',
    classificationUrl: '/index.php/vod/show%s.html',
    startPageNum: 1,
    needPostMethods: [],
    requestHeaders: null,
    imgHeaders: {
      'Referer': 'https://www.rainvi.com/',
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
    }
  },
  SILISILI: {
    name: '嘶哩嘶哩',
    index: 1,
    defaultDomain: 'https://www.silisili.link',
    searchUrl: '/search/%s-%s.html',
    classificationUrl: '/%s-%s.html',
    startPageNum: 1,
    needPostMethods: [],
    requestHeaders: null,
    imgHeaders: null
  }
};

module.exports = sites;

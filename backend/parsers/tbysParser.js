const cheerio = require('cheerio');
const axios = require('axios');
const sites = require('../config/sites');

class TbysParser {
  constructor() {
    this.site = sites.TBYS;
  }

  async fetchPage(url) {
    try {
      const response = await axios.get(url, {
        headers: this.site.imgHeaders
      });
      return response.data;
    } catch (error) {
      console.error('Fetch page error:', error);
      throw error;
    }
  }

  getImageUrl(imgUrl) {
    if (imgUrl.startsWith('//')) {
      return 'https:' + imgUrl;
    }
    return imgUrl;
  }

  parseMainData(html) {
    const $ = cheerio.load(html);
    const result = [];
    
    // Parse banner
    const bannerList = $('.swiper-wrapper > .swiper-slide');
    if (bannerList.length > 0) {
      const bannerItems = [];
      bannerList.each((i, el) => {
        const a = $(el).find('a').first();
        bannerItems.push({
          title: a.attr('title') || '',
          url: a.attr('href') || '',
          img: this.getImageUrl(a.find('img').attr('src') || '')
        });
      });
      
      result.push({
        title: '影视推荐',
        hasMore: false,
        dataType: 'BANNER_LIST',
        vodItemType: 'STYLE_16_9',
        items: bannerItems
      });
    }
    
    // Parse vod lists
    const vodList = $('div.vod-list');
    vodList.each((i, el) => {
      let title = '';
      let hasMore = false;
      let more = '';
      
      switch (i) {
        case 0:
          title = '热门电影';
          hasMore = false;
          break;
        case 1:
          title = '电影';
          hasMore = true;
          more = '1';
          break;
        case 2:
          title = '连续剧';
          hasMore = true;
          more = '2';
          break;
        case 3:
          title = '综艺';
          hasMore = true;
          more = '3';
          break;
        case 4:
          title = '动画';
          hasMore = true;
          more = '4';
          break;
      }
      
      const vodItems = [];
      $(el).find('a').each((j, a) => {
        vodItems.push({
          title: $(a).attr('title') || '',
          url: $(a).attr('href') || '',
          img: this.getImageUrl($(a).find('img').attr('data-src') || ''),
          episodes: $(a).find('div.card-content > p.subtitle').text() || ''
        });
      });
      
      if (vodItems.length > 0) {
        result.push({
          title,
          hasMore,
          more,
          dataType: 'ITEM_LIST',
          vodItemType: 'STYLE_16_9',
          items: vodItems
        });
      }
    });
    
    return { success: true, data: result };
  }

  parseDetails(url, html) {
    const $ = cheerio.load(html);
    const details = {};
    
    details.title = $('.column .box img').attr('alt') || '';
    details.img = this.getImageUrl($('.column .box img').attr('src') || '');
    details.url = url;
    
    // Tags
    const tagTitles = [];
    const tagUrls = [];
    $('.tags a').each((i, el) => {
      tagTitles.push($(el).text());
      tagUrls.push($(el).attr('href'));
    });
    details.tagTitles = tagTitles;
    details.tagUrls = tagUrls;
    
    // Info
    let updateTime = '';
    let score = '';
    let introduction = '';
    
    $('.column .is-horizontal').each((i, el) => {
      const text = $(el).text();
      if (text.includes('更新')) {
        updateTime = text.replace(/：(\s+)/, '：');
      } else if (text.includes('导演')) {
        score = text.replace(/：(\s+)/, '：');
      } else if (text.includes('简介')) {
        introduction = text.replace(/：(\s+)/, '：');
      }
    });
    
    details.updateTime = updateTime;
    details.score = score;
    details.introduction = introduction;
    
    // Play list
    const dramasList = [];
    const playTitleList = $('.play-source-box .tabs ul li');
    
    playTitleList.each((i, li) => {
      const dramas = {};
      dramas.listTitle = $(li).text();
      const dataTab = $(li).attr('data-tab');
      const playList = $(`[data-tab="${dataTab}"]`).find('a');
      
      const dramasItems = [];
      playList.each((j, a) => {
        dramasItems.push({
          index: j,
          title: $(a).text(),
          url: $(a).attr('href'),
          selected: false
        });
      });
      
      dramas.dramasItemList = dramasItems;
      dramasList.push(dramas);
    });
    
    details.dramasList = dramasList;
    
    // Recommend
    const recommendList = [];
    $('.is-one-third-mobile > a').each((i, el) => {
      recommendList.push({
        title: $(el).attr('title'),
        img: this.getImageUrl($(el).find('img').attr('data-src') || ''),
        url: $(el).attr('href')
      });
    });
    
    details.recommendList = recommendList;
    
    return { success: true, data: details };
  }

  parseSearchList(html) {
    const $ = cheerio.load(html);
    const items = [];
    
    $('.search-vod-list .column .vod-detail-box').each((i, el) => {
      const item = {};
      $(el).find('.is-multiline a').each((j, a) => {
        if ($(a).hasClass('title')) {
          item.title = $(a).text();
          item.url = $(a).attr('href');
        }
      });
      item.img = this.getImageUrl($(el).find('img').attr('src') || '');
      items.push(item);
    });
    
    return { success: true, data: items };
  }

  parseClassificationList(html) {
    const $ = cheerio.load(html);
    const items = [];
    
    $('.vod-list .column a').each((i, el) => {
      const item = {};
      item.title = $(el).attr('title');
      item.url = $(el).attr('href');
      item.img = this.getImageUrl($(el).find('img').attr('data-src') || '');
      
      const tags = [];
      $(el).find('.vod-tagsinfo span').each((j, tag) => {
        tags.push($(tag).text());
      });
      item.tags = tags;
      
      items.push(item);
    });
    
    return { success: true, data: items };
  }

  parseClassificationOptions(html) {
    const $ = cheerio.load(html);
    const result = [];
    
    const columns = $('.section .container .library-box .column');
    let index = 0;
    
    columns.each((i, el) => {
      if (!$(el).hasClass('is-hidden')) {
        index += 1;
        const classification = {
          classificationTitle: $(el).find('span').text(),
          multipleChoices: false,
          index: index,
          itemList: []
        };
        
        $(el).find('a').each((j, a) => {
          const title = $(a).text();
          const isAll = title === '全部';
          classification.itemList.push({
            title,
            value: isAll ? '' : title,
            isAll
          });
        });
        
        result.push(classification);
      }
    });
    
    // Add sort options
    const sortOptions = {
      classificationTitle: '排序',
      multipleChoices: false,
      index: index + 1,
      itemList: [
        { title: '全部', value: '', isAll: true },
        { title: '按更新', value: 'time', isAll: false },
        { title: '按人气', value: 'hits', isAll: false },
        { title: '按推荐', value: 'score', isAll: false }
      ]
    };
    result.push(sortOptions);
    
    return { success: true, data: result };
  }

  parsePlayUrl(html) {
    const $ = cheerio.load(html);
    let result = [];
    
    $('script').each((i, script) => {
      const htmlContent = $(script).html();
      if (htmlContent.includes('player_aaaa')) {
        const jsonStart = htmlContent.indexOf('{');
        const jsonEnd = htmlContent.lastIndexOf('}') + 1;
        
        try {
          const jsonText = htmlContent.substring(jsonStart, jsonEnd);
          const jsonData = JSON.parse(jsonText);
          
          let url = jsonData.url;
          if (jsonData.encrypt === 2) {
            url = Buffer.from(url, 'base64').toString('utf-8');
            url = decodeURIComponent(url);
          }
          
          const type = url.includes('m3u8') ? 'M3U8' : 'MP4';
          result.push({ url, type });
        } catch (e) {
          console.error('Parse play url error:', e);
        }
      }
    });
    
    return { success: true, data: result };
  }

  getClassificationUrl(params) {
    const montage = (id, by, year, area, cls, letter, lang, page) => {
      let url = '';
      if (id) url += `/id/${id}`;
      if (area) url += `/area/${area}`;
      if (by) url += `/by/${by}`;
      if (cls) url += `/class/${cls}`;
      if (lang) url += `/lang/${lang}`;
      if (letter) url += `/letter/${letter}`;
      if (year) url += `/year/${year}`;
      if (page) url += `/page/${page}`;
      return url;
    };
    
    const urlPart = montage(
      params[0], // id
      params[2], // by
      params[6], // year
      params[1], // area
      params[3], // class
      params[5], // letter
      params[4], // lang
      params[7]  // page
    );
    
    return this.site.defaultDomain + '/index.php/vod/show' + urlPart + '.html';
  }

  getSearchUrl(keyword, page) {
    const encodedKeyword = encodeURIComponent(keyword);
    return this.site.defaultDomain + 
           `/index.php/vod/search/page/${page}/wd/${encodedKeyword}.html`;
  }

  getFullUrl(path) {
    if (path.startsWith('http')) return path;
    return this.site.defaultDomain + path;
  }
}

module.exports = TbysParser;

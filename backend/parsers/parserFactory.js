const TbysParser = require('./tbysParser');

const ParserFactory = {
  createParser(siteIndex = 0) {
    switch (siteIndex) {
      case 0:
        return new TbysParser();
      case 1:
        return new TbysParser(); // 暂时用拖布影视的解析器代替嘶哩嘶哩
      default:
        return new TbysParser();
    }
  },
  
  getSites() {
    return [
      { index: 0, name: '拖布影视', domain: 'https://www.rainvi.com' },
      { index: 1, name: '嘶哩嘶哩', domain: 'https://www.silisili.link' }
    ];
  }
};

module.exports = ParserFactory;

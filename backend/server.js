const express = require('express');
const cors = require('cors');
const ParserFactory = require('./parsers/parserFactory');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

app.get('/api/sites', (req, res) => {
  const sites = ParserFactory.getSites();
  res.json({ success: true, data: sites });
});

app.get('/api/home', async (req, res) => {
  try {
    const { site = 0 } = req.query;
    const parser = ParserFactory.createParser(parseInt(site));
    const url = parser.site.defaultDomain;
    const html = await parser.fetchPage(url);
    const result = parser.parseMainData(html);
    res.json(result);
  } catch (error) {
    console.error('Get home data error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
});

app.get('/api/search', async (req, res) => {
  try {
    const { keyword, page = 1, site = 0 } = req.query;
    if (!keyword) {
      return res.status(400).json({ success: false, error: 'Keyword required' });
    }
    
    const parser = ParserFactory.createParser(parseInt(site));
    const url = parser.getSearchUrl(keyword, parseInt(page));
    const html = await parser.fetchPage(url);
    const result = parser.parseSearchList(html);
    res.json(result);
  } catch (error) {
    console.error('Search error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
});

app.get('/api/details', async (req, res) => {
  try {
    const { url, site = 0 } = req.query;
    if (!url) {
      return res.status(400).json({ success: false, error: 'URL required' });
    }
    
    const parser = ParserFactory.createParser(parseInt(site));
    const fullUrl = parser.getFullUrl(url);
    const html = await parser.fetchPage(fullUrl);
    const result = parser.parseDetails(fullUrl, html);
    res.json(result);
  } catch (error) {
    console.error('Get details error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
});

app.get('/api/playurl', async (req, res) => {
  try {
    const { url, site = 0 } = req.query;
    if (!url) {
      return res.status(400).json({ success: false, error: 'URL required' });
    }
    
    const parser = ParserFactory.createParser(parseInt(site));
    const fullUrl = parser.getFullUrl(url);
    const html = await parser.fetchPage(fullUrl);
    const result = parser.parsePlayUrl(html);
    res.json(result);
  } catch (error) {
    console.error('Get play url error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
});

app.get('/api/classification', async (req, res) => {
  try {
    const { site = 0 } = req.query;
    const parser = ParserFactory.createParser(parseInt(site));
    const url = parser.site.defaultDomain + '/index.php/vod/show/id/1.html';
    const html = await parser.fetchPage(url);
    const result = parser.parseClassificationOptions(html);
    res.json(result);
  } catch (error) {
    console.error('Get classification error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
});

app.get('/api/classification/list', async (req, res) => {
  try {
    const { params, site = 0 } = req.query;
    const parser = ParserFactory.createParser(parseInt(site));
    const paramArray = params ? JSON.parse(params) : ['', '', '', '', '', '', '', '1'];
    const url = parser.getClassificationUrl(paramArray);
    const html = await parser.fetchPage(url);
    const result = parser.parseClassificationList(html);
    res.json(result);
  } catch (error) {
    console.error('Get classification list error:', error);
    res.status(500).json({ success: false, error: error.message });
  }
});

app.listen(PORT, () => {
  console.log(`Server running on http://localhost:${PORT}`);
});

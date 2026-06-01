#Mechanize (para acessar a página web, coletar e fazer o parse do HTML)
require "mechanize"
require "json"

selectors = {
    title:'h1#product_title',
    brand:'div.product_brand',
    categories: 'div > nav > a',
    description: 'div#tab-description',
    
    sku_items:'div.variant-section',               #skus = {name: STRING, current_price: FLOAT/NULL, old_price: FLOAT/NULL, name_available: BOOLEAN}
    sku_item_title:'div.vname',
    sku_item_price:'div.vprice',
    sku_item_old_price:'div.vprice-old',
    sku_availability:'div.vunavail',
    
    properties_table_rows:'div#tab-specs',   #specification [{label:STRING, value: STRING}, ...]
    spec_label: '',
    
    review_section:'div#tab-reviews',
    reviewer_name:'div.reviewer-name',           #review = [{name:STRING, date:STRING, score:INT, text:STRING}, ...]
    review_date:'div.reviewer-date',
    review_score: 'div.reviewer-stars',
    review_content:'p.review-text',
    average_score:'div.avg-score',
    
}

url = 'https://infosimples.com/vagas/desafio/stellarcraft/product.html'

agent = Mechanize.new

resposta_final = {}

agent.get(url)

parsed_html = agent.page.parser
reg = /<.*\b[^>]*>(.*?)<\/.*>/

resposta_final['title'] = parsed_html.css('h1#product_title').text
resposta_final['brand'] = parsed_html.css('div.product-brand').text

# resposta_final['categories'] = parsed_html.css('div > nav > a').text
# resposta_final['description'] = parsed_html.css('div.tab-description').text
# resposta_final['skus'] = parsed_html.css('div.variant-section').text
# resposta_final['specification'] = parsed_html.css('div#tab-specs').text
# resposta_final['reviews'] = parsed_html.css('div#tab-reviews').text

categories_html = parsed_html.css('div > nav').inner_html
resposta_final['categories'] = categories_html.scan(reg)

description_html = parsed_html.css('div#tab-description').inner_html
description_paragraphs = description_html.scan(reg)
resposta_final['description'] = description_paragraphs.join('\n')





# Split chunks starting at the opening tag structure
variants_html = parsed_html.css('div.variant-section').inner_html
variant_chunks = variants_html.split('<div class="variant-btn')

name_regex      = /<meta itemprop="name" content="([^"]+)"/
meta_price      = /<meta itemprop="price" content="([^"]+)"/
data_old_price  = /data-old-price="([^"]*)"/
# Ignore index 0 as it's the header text before the first block
variants = []
variant_chunks[1..-1].each do |chunk|
  # 1. Determine availability by looking at the cut boundary/class list
  is_available = !chunk.start_with?(' unavailable')

  # 2. Extract configuration name
  name = chunk[name_regex, 1]

  # 3. Extract and convert Current Price
  raw_price = chunk[meta_price, 1]
  current_price = raw_price ? raw_price.to_f : nil

  # 4. Extract and convert Old Price (cleaned up from data-old-price attribute)
  raw_old_price = chunk[data_old_price, 1]
  if raw_old_price && !raw_old_price.empty?
    # Convert "R$ 5.999.990,00" -> "5999990.00" -> Float
    cleaned_old_price = raw_old_price.gsub(/[^\d,]/, '').tr(',', '.').to_f
    old_price = cleaned_old_price > 0 ? cleaned_old_price : nil
  else
    old_price = nil
  end

  variants << {
    'name'           => name,
    'current_price'  => current_price,
    'old_price'      => old_price,
    'name_available' => is_available
  }
end

pp variants



resposta_final['skus'] = variants

specifications_html = parsed_html.css('table.specs-table').inner_html
labelValue= specifications_html.scan(reg)

specs = labelValue.each_slice(2).map do |key, value|
    {label: key, value: value}
end

resposta_final['specification'] = specs


reviews_html = parsed_html.css('div#tab-reviews').inner_html
pp reviews_html

# card_regex = /<div class="review-card">.*<\/div>\s*<\/div>/m

name_regex  = /<div class="reviewer-name">(.*?)<\/div>/
date_regex  = /<div class="reviewer-date">(.*?)<\/div>/
stars_regex = /<div class="review-stars">(.*?)<\/div>/
text_regex  = /<p class="review-text">(.*?)<\/p>/

reviews_arr = reviews_html.split('<div class="review-card">')
# pp reviews_arr

reviews = []


reviews_arr[1..-1].each do |card_block|
  name  = card_block[name_regex, 1]
  date  = card_block[date_regex, 1]
  stars_str = card_block[stars_regex, 1]
  text  = card_block[text_regex, 1]
  
  score = stars_str ? stars_str.count('★') : 0

  reviews << {
    name: name,
    date: date,
    score: score,
    text: text
  }
end

pp reviews

resposta_final['reviews'] = reviews

avg_score = parsed_html.css('div.avg-score').text
resposta_final['reviews_average_score'] = avg_score.to_f

resposta_final['url'] = parsed_html.url


File.open('produto.json','w') {|f| f.write(JSON.dump(resposta_final)) }
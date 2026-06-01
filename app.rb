#Mechanize (para acessar a página web, coletar e fazer o parse do HTML)
require "mechanize"
require "json"


def parse_price(price_string)
  return nil if price_string.nil? || price_string.strip.empty?
  
  cleaned = price_string.gsub(/[^\d,]/, '').tr(',', '.')
  cleaned.empty? ? nil : cleaned.to_f
end

# Helper to map star strings to integers (e.g., "★★★★☆" -> 4)
def parse_stars(stars_string)
  stars_string ? stars_string.count('★') : 0
end



# inicializacao variaveis

url = 'https://infosimples.com/vagas/desafio/stellarcraft/product.html'
agent = Mechanize.new
agent.get(url)
parsed_html = agent.page.parser #cria um objeto nokigiri

resposta_final = {}


resposta_final['title'] = parsed_html.css('h1#product_title').text
resposta_final['brand'] = parsed_html.css('div.product-brand').text


resposta_final['categories'] = parsed_html.css('div > nav > a').map {|a| a.text.strip}

# # description_paragraphs = description_html.scan(reg)
# description_html = parsed_html.css('div#tab-description').inner_html
# resposta_final['description'] = description_paragraphs.join('\n')

resposta_final['description'] = parsed_html.css('div#tab-description p').map { |p| p.text.strip }.join("\n")



resposta_final['skus'] = parsed_html.css('div.variant-section .variant-btn').map do |btn|
  {
    'name'           => btn.at_css('meta[itemprop="name"]')&.[]('content'),
    'current_price'  => parse_price(btn['data-price']),
    'old_price'      => parse_price(btn['data-old-price']),
    'name_available' => !btn['class'].include?('unavailable')
  }
end

resposta_final['specification'] = parsed_html.css('table.specs-table tr').map do |row|
  label = row.at_css('td:first-child')&.text&.strip
  value = row.at_css('td:last-child')&.text&.strip
  { label: label, value: value }
end

# specifications_html = parsed_html.css('table.specs-table').inner_html
# labelValue= specifications_html.scan(reg)

# specs = labelValue.each_slice(2).map do |key, value|
#     {label: key, value: value}
# end

# resposta_final['specification'] = specs


resposta_final['reviews'] = parsed_html.css('div#tab-reviews .review-card').map do |card|
  {
    name:  card.at_css('.reviewer-name')&.text&.strip,
    date:  card.at_css('.reviewer-date')&.text&.strip,
    score: parse_stars(card.at_css('.review-stars')&.text),
    text:  card.at_css('.review-text')&.text&.strip
  }
end


avg_score = parsed_html.at_css('div.avg-score')&.text
resposta_final['reviews_average_score'] = avg_score ? avg_score.to_f : 0.0

resposta_final['url'] = parsed_html.url


File.open('produto.json','w') {|f| f.write(JSON.dump(resposta_final)) }
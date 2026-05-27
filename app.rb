#Mechanize (para acessar a página web, coletar e fazer o parse do HTML)
require "mechanize"
require "json"

url = 'https://infosimples.com/vagas/desafio/stellarcraft/product.html'

agent = Mechanize.new

resposta_final = {}

agent.get(url)

parsed_html = agent.page.parser

resposta_final['title'] = parsed_html.css('h1#product_title').text
resposta_final['brand'] = parsed_html.css('div.product_brand').text

# resposta_final['categories'] = parsed_html.css('div > nav > a').text
# resposta_final['description'] = parsed_html.css('div.tab-description').text
# resposta_final['skus'] = parsed_html.css('div.variant-section').text
# resposta_final['specification'] = parsed_html.css('div#tab-specs').text
# resposta_final['reviews'] = parsed_html.css('div#tab-reviews').text

categories_html = parsed_html.css('div > nav > a')
resposta_final['categories'] = []

description_html = parsed_html.css('div.tab-description')
resposta_final['description'] = []

variants_html = parsed_html.css('div.variant-section')
resposta_final['skus'] = []

specifications_html = parsed_html.css('div#tab-specs')
resposta_final['specification'] = []

reviews_html = parsed_html.css('div#tab-reviews').text
resposta_final['reviews'] = []

avg_score = parsed_html.css('div.avg-score').text
resposta_final['reviews_average_score'] = avg_score.to_f

# resposta_final['reviews_average_score'] = parsed_html.css('div.avg-score').text

resposta_final['url'] = parsed_html.url


File.open('produto.json','w') {|f| f.write(JSON.dump(resposta_final)) }
#Mechanize (para acessar a página web, coletar e fazer o parse do HTML)
require "mechanize"
require "json"

url = 'https://infosimples.com/vagas/desafio/stellarcraft/product.html'

agent = Mechanize.new

resposta_final = {}

agent.get(url)

parsed_html = agent.page.parser

resposta_final['title'] = parsed_html.css('h1#product_title').text

File.open('produto.json','w') {|f| f.write(JSON.dump(resposta_final)) }

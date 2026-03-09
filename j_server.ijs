NB. =========================================================
NB. J DB Service (j_server) - J Version
NB. =========================================================

lib =: '/home/coco/src/j_server/libwrapper.so'

db_init          =: (lib,' db_init i * * * *')&cd
write_sql        =: (lib,' write_sql n *')&cd
get_result       =: (lib,' get_result x')&cd
update_html      =: (lib,' update_html n *')&cd
start_httpd      =: (lib,' start_httpd n *')&cd

NB. 検索状態管理用
get_active_btn   =: (lib,' get_active_btn i')&cd
get_addr_val     =: (lib,' get_addr_val x')&cd
get_zip_val      =: (lib,' get_zip_val x')&cd
clear_status     =: (lib,' clear_status n')&cd

nullterm =: 3 : 'y , 0{a.'

peek_ptr =: 3 : 0
  if. y = 0 do. '' return. end.
  15!:1 y, 0, _1, 2
)

NB. =========================================================
NB. UI コンポーネント
NB. =========================================================

header_html =: 3 : 0

  h =. '<html><head><meta charset="UTF-8">'
  h =. h , '<title>J DB Service</title>'

NB. favicon
  h =. h , '<link rel="icon" href="https://www.jsoftware.com/images/jblue.png">'

NB. CSS
  h =. h , '<style>'

  h =. h , 'body{margin:0;font-family:sans-serif;background:#f0f2f5;}'

  h =. h , '.header{background:#1a1a1a;color:white;padding:0 20px;display:flex;align-items:center;justify-content:space-between;height:65px;}'

  h =. h , '.nav-btn{display:inline-flex;align-items:center;padding:6px 16px;margin-right:12px;border-radius:20px;text-decoration:none;font-size:13px;font-weight:bold;color:white;border:1px solid rgba(255,255,255,0.4);background:rgba(255,255,255,0.1);}'

  h =. h , '.container{padding:40px;max-width:1000px;margin:0 auto;}'

  h =. h , '.search-row{display:flex;gap:20px;margin-bottom:20px;}'

  h =. h , '.card{background:white;padding:25px;border-radius:8px;box-shadow:0 4px 6px rgba(0,0,0,0.1);flex:1;margin-bottom:20px;}'

  h =. h , '.btn-box{display:flex;gap:8px;justify-content:flex-end;}'

  h =. h , '.action-btn{display:inline-flex;align-items:center;gap:6px;padding:8px 14px;border-radius:6px;text-decoration:none;font-size:13px;font-weight:bold;color:white;border:none;}'

  h =. h , '.maps-btn{background:#ea4335;}'
  h =. h , '.ai-btn{background:#10a37f;}'

  h =. h , 'input[type=text]{width:100%;box-sizing:border-box;padding:12px;border:1px solid #ddd;border-radius:4px;}'

  h =. h , 'button.search-btn{width:100%;padding:12px;background:#339933;color:white;border:none;border-radius:4px;margin-top:10px;font-weight:bold;}'

  h =. h , 'table{width:100%;border-collapse:collapse;margin-top:20px;}'

  h =. h , 'td{border-bottom:1px solid #eee;padding:12px;}'

  h =. h , '</style>'

NB. JavaScript

  h =. h , '<script>'

  h =. h , 'function openMap(addr){'
  h =. h , 'window.open("https://www.google.com/maps/search/"+encodeURIComponent(addr));}'

  h =. h , 'function openAI(addr){'
  h =. h , 'window.open("https://chatgpt.com/?q="+encodeURIComponent(addr+" について詳しく教えて"));}'

  h =. h , '</script>'

NB. header bar

  h =. h , '</head><body>'

  h =. h , '<div class="header">'

  h =. h , '<div style="display:flex;align-items:center;">'
  h =. h , '<img src="https://www.jsoftware.com/images/jblue.png" style="height:40px;margin-right:15px;">'
  h =. h , '<span style="font-size:2rem;font-weight:bold;">J DB サービス</span>'
  h =. h , '</div>'

  h =. h , '<div>'
  h =. h , '<a href="https://ja.wikipedia.org/wiki/J_(%E3%83%97%E3%83%AD%E3%82%B0%E3%83%A9%E3%83%9F%E3%83%B3%E3%82%B0%E8%A8%80%E8%AA%9E)" class="nav-btn">Info</a>'
  h =. h , '<a href="/docs/readme.html" class="nav-btn">ReadMe</a>'
  h =. h, '    <img src="https://sv1.etech21.net/assets/eTech21.png" style="height:35px;margin-right:10px;" alt="e-Tech21 Logo">'
  h =. h, '    <span style="font-size:1.5rem;color:#ccc;">e-Tech21.net</span>'

  h =. h , '</div>'

  h =. h , '</div>'

  h =. h , '<div class="container">'

  h
)

form_html =: 3 : 0
  'qAddr qZip' =. y
  f =. '<div class="search-row">'
  f =. f , '<div class="card"><h2>住所検索</h2><form method="GET">'
  f =. f , '<input type="text" name="addr" value="',qAddr,'" placeholder="新宿区歌舞伎町">'
  f =. f , '<button type="submit" name="addr-btn" value="1" class="search-btn">住所から調べる</button></form></div>'
  f =. f , '<div class="card"><h2>郵便番号検索</h2><form method="GET">'
  f =. f , '<input type="text" name="zip" value="',qZip,'" maxlength="7">'
  f =. f , '<button type="submit" name="zip-btn" value="1" class="search-btn">番号から調べる</button></form></div>'
  f =. f , '</div>'
)

make_row =: 3 : 0
  line =. >y
  tab =. 9{a.
  idx =. line i. tab
  zp =. idx {. line
  addr =. (idx+1) }. line
  r =. '<tr><td>〒',(3{.zp),'-',(3}.zp),'</td><td>',addr,'</td>'
  r =. r , '<td><div class="btn-box"><button onclick="openMap(''',addr,''')" class="action-btn maps-btn">MAP</button>'
  r =. r , '<button onclick="openAI(''',addr,''')" class="action-btn ai-btn">AI</button></div></td></tr>'
)

render_page =: 3 : 0
  'mode key' =. y
  if. mode -: 'addr' do.
    sql =. 'SELECT CONCAT(zipcode,"\t",prefectures,city,town) FROM zipcode WHERE CONCAT(prefectures,city,town) LIKE "%',key,'%" LIMIT 50;'
    qAddr =. key [ qZip =. ''
  else.
    sql =. 'SELECT CONCAT(zipcode,"\t",prefectures,city,town) FROM zipcode WHERE zipcode LIKE "',key,'%" LIMIT 50;'
    qAddr =. '' [ qZip =. key
  end.
  write_sql < nullterm sql
  raw =. peek_ptr >@{ get_result ''
  res =. ''
  if. #raw do.
    rows =. <;._2 raw,(10{a.)
    res =. '<div class="card"><table>', (; make_row"0 rows) ,'</table></div>'
  else.
    res =. '<div class="card">該当なし: ', key, '</div>'
  end.
  full =. (header_html '') , (form_html qAddr;qZip) , res , '</div></body></html>'
  update_html < nullterm full
  full
)

server_run =: 3 : 0
  db_init (nullterm each '127.0.0.1';'cocozip';'BB4-QerHVORyNIzr';'zipcode_db')
  initial =. render_page 'addr';'銀座'
  start_httpd < nullterm initial
  echo 'J DB Service (j_server) started http://127.0.0.1:8110/'

  while. 1 do.
    btn =. >@{ get_active_btn ''
    if. btn > 0 do.
      if. btn = 1 do.
        val =. peek_ptr >@{ get_addr_val ''
        if. #val do. render_page 'addr';val end.
      elseif. btn = 2 do.
        val =. peek_ptr >@{ get_zip_val ''
        if. #val do. render_page 'zip';val end.
      end.
      clear_status ''
      echo 'REQ Processed: Btn=',":btn
    end.
    6!:3 [ 0.1
  end.
)

server_run ''

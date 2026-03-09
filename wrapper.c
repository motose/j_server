#include <mysql/mysql.h>
#include <microhttpd.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define PORT 8110
#define MAX_ROWS 50
#define MAX_COL_LEN 512

static MYSQL *conn = NULL;
static char html_buf[32768]; // 少し大きめに確保
static char result_buf[MAX_ROWS * MAX_COL_LEN];

// --- 検索状態管理 ---
static char addr_val[256] = {0};
static char zip_val[256] = {0};
static int active_btn = 0; // 0:なし, 1:addr-btn, 2:zip-btn

static struct MHD_Daemon *http_daemon = NULL;

// J言語から状態を確認・操作するための関数
int get_active_btn() { return active_btn; }
const char* get_addr_val() { return addr_val; }
const char* get_zip_val() { return zip_val; }
void clear_status() { active_btn = 0; }

int db_init(const char* host, const char* user, const char* pass, const char* db) {
    conn = mysql_init(NULL);
    if(!mysql_real_connect(conn, host, user, pass, db, 0, NULL, 0)) return 0;
    printf("DB connected\n");
    return 1;
}

void write_sql(const char* sql) {
    if(!conn) return;
    mysql_query(conn, sql);
    MYSQL_RES *res = mysql_store_result(conn);
    result_buf[0] = 0;
    if(!res) return;

    MYSQL_ROW row;
    int count = 0;
    while((row = mysql_fetch_row(res)) && count < MAX_ROWS) {
        if(count > 0) strcat(result_buf, "\n");
        strncat(result_buf, row[0] ? row[0] : "", MAX_COL_LEN - 1);
        count++;
    }
    mysql_free_result(res);
}

char* get_result() { return result_buf; }

void update_html(const char* html_text) {
    strncpy(html_buf, html_text, sizeof(html_buf) - 1);
}

static enum MHD_Result answer_to_connection(
    void *cls, struct MHD_Connection *connection, const char *url,
    const char *method, const char *version, const char *upload_data,
    size_t *upload_data_size, void **con_cls) {

    // ボタンの押下（name属性）を検知
    const char *a_btn = MHD_lookup_connection_value(connection, MHD_GET_ARGUMENT_KIND, "addr-btn");
    const char *z_btn = MHD_lookup_connection_value(connection, MHD_GET_ARGUMENT_KIND, "zip-btn");
    const char *a_val = MHD_lookup_connection_value(connection, MHD_GET_ARGUMENT_KIND, "addr");
    const char *z_val = MHD_lookup_connection_value(connection, MHD_GET_ARGUMENT_KIND, "zip");

    if (a_btn) {
        if (a_val) strncpy(addr_val, a_val, 255);
        active_btn = 1;
    } else if (z_btn) {
        if (z_val) strncpy(zip_val, z_val, 255);
        active_btn = 2;
    }

    // 🔁 JがHTMLを更新するまで待機（最大2秒）
    int wait_ms = 0;
    while (active_btn != 0 && wait_ms < 2000) {
        usleep(10000); // 10ms
        wait_ms += 10;
    }

    struct MHD_Response *response = MHD_create_response_from_buffer(
        strlen(html_buf), (void*)html_buf, MHD_RESPMEM_MUST_COPY);
    MHD_add_response_header(response, "Content-Type", "text/html; charset=utf-8");
    int ret = MHD_queue_response(connection, MHD_HTTP_OK, response);
    MHD_destroy_response(response);
    return (enum MHD_Result)ret;
}

void start_httpd(const char *html_text) {
    strncpy(html_buf, html_text, sizeof(html_buf) - 1);
    if(http_daemon) return;
    http_daemon = MHD_start_daemon(MHD_USE_INTERNAL_POLLING_THREAD, PORT, NULL, NULL, &answer_to_connection, NULL, MHD_OPTION_END);
    printf("HTTPD running on port %d\n", PORT);
}

void stop_httpd() { if(http_daemon) MHD_stop_daemon(http_daemon); }

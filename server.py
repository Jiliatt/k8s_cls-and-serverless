import socket
import threading

PORT = 8080
HOST = '0.0.0.0'

def handle_client(conn, addr):
    """Обработать одного клиента"""
    try:
        # Получить HTTP запрос от клиента
        request = conn.recv(4096)
        
        # Подготовить тело ответа
        body = "Hello! motherfucker"
        
        # Собрать HTTP ответ строкой
        response = (
            "HTTP/1.1 200 OK\r\n"
            "Content-Type: text/plain\r\n"
            f"Content-Length: {len(body)}\r\n"
            "Connection: close\r\n"
            "\r\n"
            + body
        )
        
        # Отправить ответ клиенту (перевести в байты)
        conn.sendall(response.encode())
        
    except Exception as e:
        print(f"Ошибка: {e}")
    finally:
        conn.close()

def start_server():
    """Запустить HTTP сервер"""
    # Создать TCP сокет
    server_socket = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    
    # Позволить переиспользовать адрес (иначе "Address already in use")
    server_socket.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    
    # Привязать сокет к адресу и порту
    server_socket.bind((HOST, PORT))
    
    # Начать слушать входящие подключения (очередь из 5)
    server_socket.listen(5)
    print(f"Сервер запущен на {HOST}:{PORT}")
    
    try:
        while True:
            # Принять новое подключение
            conn, addr = server_socket.accept()
            
            # Обработать клиента в отдельном потоке (чтобы одновременно обрабатывать нескольких)
            thread = threading.Thread(target=handle_client, args=(conn, addr))
            thread.daemon = True  # Поток автоматически завершится, если главное приложение упадет
            thread.start()
            
    except KeyboardInterrupt:
        print("\nСервер остановлен")
    finally:
        server_socket.close()

if __name__ == "__main__":
    start_server()


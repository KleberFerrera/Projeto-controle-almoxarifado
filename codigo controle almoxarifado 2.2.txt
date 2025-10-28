import sqlite3
import tkinter as tk
from tkinter import messagebox
from tkinter import ttk

# Conexão com o banco
conn = sqlite3.connect('almoxarifado.db')
cursor = conn.cursor()

# Criação da tabela
cursor.execute('''
CREATE TABLE IF NOT EXISTS materiais (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nome TEXT NOT NULL,
    quantidade INTEGER DEFAULT 0
)
''')
conn.commit()

# Lista de materiais
materiais = [
    "Açúcar", "Chá", "Filtro de café", "Papel higiênico", "Papel toalha",
    "Sabonete líquido", "Apagador para quadro branco", "Caneta azul", "Clips",
    "Copo", "Corretiva em fita", "Fita de polipropileno", "Grampo", "Lápis preto",
    "Papel sulfite A4 branco", "Pasta portfólio", "Pincel para quadro branco preto",
    "Pincel para quadro branco vermelho", "Refil para quadro branco preto",
    "Refil para quadro branco vermelho", "Régua 30 cm", "Tesoura pequena" , "Super bond"
]

# Insere os materiais apenas se a tabela estiver vazia
cursor.execute("SELECT COUNT(*) FROM materiais")
if cursor.fetchone()[0] == 0:
    for item in materiais:
        cursor.execute("INSERT INTO materiais (nome, quantidade) VALUES (?, ?)", (item, 0))
    conn.commit()

# Funções
def atualizar_estoque():
    lista.delete(*lista.get_children())
    cursor.execute("SELECT nome, quantidade FROM materiais ORDER BY nome")
    for nome, qtd in cursor.fetchall():
        lista.insert("", "end", values=(nome, f"{qtd} unidades"))

def validar_quantidade():
    valor = quantidade.get()
    if not valor.isdigit() or int(valor) <= 0:
        messagebox.showerror("❌ Erro", "Digite uma quantidade numérica positiva.")
        return None
    return int(valor)

def entrada():
    nome = material.get()
    qtd = validar_quantidade()
    if qtd is None:
        return
    cursor.execute("UPDATE materiais SET quantidade = quantidade + ? WHERE nome = ?", (qtd, nome))
    conn.commit()
    atualizar_estoque()
    messagebox.showinfo("✅ Sucesso", f"Entrada registrada: {qtd} unidades de {nome}")

def saida():
    nome = material.get()
    qtd = validar_quantidade()
    if qtd is None:
        return
    cursor.execute("SELECT quantidade FROM materiais WHERE nome = ?", (nome,))
    atual = cursor.fetchone()[0]
    if atual >= qtd:
        cursor.execute("UPDATE materiais SET quantidade = quantidade - ? WHERE nome = ?", (qtd, nome))
        conn.commit()
        atualizar_estoque()
        messagebox.showinfo("✅ Sucesso", f"Saída registrada: {qtd} unidades de {nome}")
    else:
        messagebox.showerror("❌ Erro", f"Estoque insuficiente. Disponível: {atual}")

def fechar_app():
    conn.close()
    app.destroy()

# Interface
app = tk.Tk()
app.title("📦 Controle de Almoxarifado")
app.geometry("600x650")
app.configure(bg="#e9edf0")
app.protocol("WM_DELETE_WINDOW", fechar_app)

# Estilo
style = ttk.Style()
style.theme_use("clam")
style.configure("TLabel", background="#e9edf0", font=("Segoe UI", 10))
style.configure("TButton", font=("Segoe UI", 10, "bold"))
style.configure("TCombobox", font=("Segoe UI", 10))
style.configure("Treeview.Heading", font=("Segoe UI", 10, "bold"))
style.configure("Treeview", rowheight=25)

# Título
ttk.Label(app, text="📋 Sistema de Controle de Almoxarifado", font=("Segoe UI", 16, "bold")).pack(pady=15)

# Seção de entrada
frame = ttk.LabelFrame(app, text="Registrar movimentação", padding=15)
frame.pack(padx=20, pady=10, fill="x")

ttk.Label(frame, text="Material:").grid(row=0, column=0, padx=5, pady=5, sticky="w")
material = tk.StringVar()
material.set(materiais[0])
ttk.Combobox(frame, textvariable=material, values=materiais, state="readonly", width=35).grid(row=0, column=1, padx=5, pady=5)

ttk.Label(frame, text="Quantidade:").grid(row=1, column=0, padx=5, pady=5, sticky="w")
quantidade = ttk.Entry(frame, width=10)
quantidade.grid(row=1, column=1, padx=5, pady=5, sticky="w")

btn_frame = ttk.Frame(frame)
btn_frame.grid(row=2, column=0, columnspan=2, pady=10)

ttk.Button(btn_frame, text="➕ Registrar Entrada", command=entrada).grid(row=0, column=0, padx=10)
ttk.Button(btn_frame, text="➖ Registrar Saída", command=saida).grid(row=0, column=1, padx=10)

# Seção de estoque
estoque_frame = ttk.LabelFrame(app, text="📦 Estoque Atual", padding=10)
estoque_frame.pack(padx=20, pady=10, fill="both", expand=True)

lista = ttk.Treeview(estoque_frame, columns=("Material", "Quantidade"), show="headings")
lista.heading("Material", text="Material")
lista.heading("Quantidade", text="Quantidade")
lista.column("Material", width=300)
lista.column("Quantidade", width=150)
lista.pack(side="left", fill="both", expand=True)

scrollbar = ttk.Scrollbar(estoque_frame, orient="vertical", command=lista.yview)
lista.configure(yscrollcommand=scrollbar.set)
scrollbar.pack(side="right", fill="y")

atualizar_estoque()

# Rodapé
ttk.Label(app, text="Desenvolvido por Klebson • 2025", font=("Segoe UI", 9)).pack(pady=10)

app.mainloop()

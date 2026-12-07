import sqlite3
import unittest
from pathlib import Path

class Estrutura(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.addCleanup(self.db.close)
        self.db.execute("PRAGMA foreign_keys=ON")
        self.db.executescript((Path(__file__).resolve().parents[1]/"migrations/0001_estrutura_escolar.sql").read_text(encoding="utf-8"))
        self.db.executescript("""
        INSERT INTO escolas(id,nome) VALUES ('e1','Ficticia A'),('e2','Ficticia B');
        INSERT INTO anos_letivos VALUES ('a1','e1',2027),('a2','e2',2027);
        INSERT INTO cursos VALUES ('c1','e1','Curso A','tecnico'),('c2','e2','Curso B','regular');
        INSERT INTO turmas VALUES ('t1','e1','a1','c1','Turma A',1,'noite');
        INSERT INTO disciplinas VALUES ('d1','e1','Disciplina A'),('d2','e2','Disciplina B');
        """)
    def rejeita(self, sql):
        with self.assertRaises(sqlite3.IntegrityError):
            self.db.execute(sql)
    def test_ano_duplicado(self):
        self.rejeita("INSERT INTO anos_letivos VALUES ('a3','e1',2027)")
    def test_turma_outra_escola(self):
        self.rejeita("INSERT INTO turmas VALUES ('t2','e1','a2','c1','B',1,'noite')")
    def test_curso_outra_escola(self):
        self.rejeita("INSERT INTO turmas VALUES ('t2','e1','a1','c2','B',1,'noite')")
    def test_disciplina_outra_escola(self):
        self.rejeita("INSERT INTO ofertas_disciplinas VALUES ('o1','e1','t1','d2')")
    def test_oferta_valida_e_duplicada(self):
        self.db.execute("INSERT INTO ofertas_disciplinas VALUES ('o1','e1','t1','d1')")
        self.rejeita("INSERT INTO ofertas_disciplinas VALUES ('o2','e1','t1','d1')")
    def test_configuracao(self):
        self.db.execute("INSERT INTO configuracoes_escolares(escola_id) VALUES ('e1')")
        self.assertEqual(self.db.execute("SELECT minimo_sugestoes_semanais,proteger_fim_semana FROM configuracoes_escolares").fetchone(),(3,1))
        self.rejeita("UPDATE configuracoes_escolares SET minimo_sugestoes_semanais=2")
        self.rejeita("UPDATE configuracoes_escolares SET proteger_fim_semana=0")
    def test_integridade(self):
        self.assertEqual(self.db.execute("PRAGMA foreign_key_check").fetchall(),[])
if __name__ == "__main__":
    unittest.main()

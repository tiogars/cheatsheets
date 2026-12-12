---
marp: true
theme: default
paginate: true
title: C#
---

<style>
@import url('https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@400;700&family=Fira+Code:wght@400;500;700&display=swap');

:root {
  --color-background: #0d1117;
  --color-foreground: #c9d1d9;
  --color-heading: #58a6ff;
  --color-accent: #7ee787;
  --color-code-bg: #161b22;
  --color-border: #30363d;
  --font-default: 'Noto Sans JP', 'Hiragino Kaku Gothic ProN', 'Meiryo', sans-serif;
  --font-code: 'Fira Code', 'Consolas', 'Monaco', monospace;
}

section {
  background-color: var(--color-background);
  color: var(--color-foreground);
  font-family: var(--font-default);
  font-weight: 400;
  box-sizing: border-box;
  border-left: 4px solid var(--color-accent);
  position: relative;
  line-height: 1.6;
  font-size: 20px;
  padding: 56px;
}

h1, h2, h3, h4, h5, h6 {
  font-weight: 700;
  color: var(--color-heading);
  margin: 0;
  padding: 0;
  font-family: var(--font-code);
}

h1 {
  font-size: 52px;
  line-height: 1.3;
  text-align: left;
}

h1::before {
  content: '# ';
  color: var(--color-accent);
}

h2 {
  font-size: 38px;
  margin-bottom: 40px;
  padding-bottom: 12px;
  border-bottom: 2px solid var(--color-border);
}

h2::before {
  content: '## ';
  color: var(--color-accent);
}

ul, ol {
  padding-left: 32px;
}

li {
  margin-bottom: 10px;
}

li::marker {
  color: var(--color-accent);
}

table {
  font-size: 18px;
  border-collapse: collapse;
}

th, td {
  border: 1px solid var(--color-border);
  padding: 8px 12px;
}

th {
  color: var(--color-heading);
  font-family: var(--font-code);
}

pre {
  background-color: var(--color-code-bg);
  border: 1px solid var(--color-border);
  border-radius: 6px;
  padding: 16px;
  overflow-x: auto;
  font-family: var(--font-code);
  font-size: 16px;
  line-height: 1.5;
}

code {
  background-color: var(--color-code-bg);
  color: var(--color-accent);
  padding: 2px 6px;
  border-radius: 3px;
  font-family: var(--font-code);
  font-size: 0.9em;
}

pre code {
  background-color: transparent;
  padding: 0;
  color: var(--color-foreground);
}

section.lead {
  border-left: 4px solid var(--color-accent);
  display: flex;
  flex-direction: column;
  justify-content: center;
}

section.lead h1 {
  margin-bottom: 24px;
}

section.lead p {
  font-size: 22px;
  color: var(--color-foreground);
  font-family: var(--font-code);
}

strong {
  color: var(--color-accent);
  font-weight: 700;
}
</style>

<!-- _class: lead -->

# C#

Syntaxe, types et fonctionnalités essentielles du langage.

---

## C# : démarrer

Documentation : [Guide C#](https://learn.microsoft.com/fr-fr/dotnet/csharp/)
et [visite guidée](https://learn.microsoft.com/fr-fr/dotnet/csharp/tour-of-csharp/).

Fiche complémentaire : [DevSheets — C#](https://devsheets.io/sheets/csharp)

**Prérequis :** SDK .NET installé.

```shell
dotnet new console -n Demo
cd Demo
dotnet run
dotnet watch
```

Le projet console généré utilise les instructions de niveau supérieur.
`dotnet watch` relance l’application lors des modifications.

---

## C# : types et contrôle de flux

`var` déduit le type à la compilation ; `string?` indique une valeur nullable.

```csharp
string name = "Ada";
string? nickname = null;
int age = 36;
var message = $"Bonjour {name}, {age} ans";
```

Conditions, correspondance de motifs et boucle :

```csharp
if (age >= 18)
    Console.WriteLine(message);

string category = age switch
{
    < 13 => "enfant",
    < 18 => "adolescent",
    _ => "adulte"
};

foreach (var character in name)
    Console.WriteLine(character);
```

---

## C# : collections et LINQ

LINQ filtre et transforme une séquence ; `ToArray` matérialise le résultat.

```csharp
using System.Linq;

int[] numbers = [1, 2, 3, 4, 5];
int[] evenSquares = numbers
    .Where(n => n % 2 == 0)
    .Select(n => n * n)
    .ToArray();
```

Les collections génériques courantes incluent `List<T>`,
`Dictionary<TKey, TValue>` et `HashSet<T>`.

---

## C# : méthodes et types

Les paramètres sont typés ; une expression lambda peut être utilisée
pour représenter une fonction.

```csharp
static int Add(int left, int right) => left + right;

int result = Add(2, 3);
Func<int, int> doubleValue = value => value * 2;
```

Un `record` convient aux données dont l’égalité dépend des valeurs :

```csharp
var person = new Person("Ada", 36);
var adult = person with { Age = 37 };

public record Person(string Name, int Age);
```

---

## C# : programmation asynchrone

`await` attend une opération sans bloquer le thread appelant.
Propager un `CancellationToken` permet à l’appelant d’annuler le travail.

```csharp
static async Task<string> ReadAsync(
    HttpClient client,
    CancellationToken cancellationToken)
{
    using var response = await client.GetAsync(
        "https://example.com",
        cancellationToken);
    response.EnsureSuccessStatusCode();
    return await response.Content.ReadAsStringAsync(cancellationToken);
}
```

Réutiliser `HttpClient` plutôt que d’en créer un par requête.

---
marp: true
theme: default
paginate: true
title: .NET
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

# .NET

Commandes depuis la racine du projet concerné.

---

## .NET : créer et exécuter

**Versions de référence (11 novembre 2026) :** SDK .NET 11.0.100 (STS) et 10.0.404 (LTS).

**Prérequis :** SDK .NET installé.

```shell
dotnet --info
dotnet new list
dotnet new webapi -n Demo.Api
dotnet restore Demo.Api
dotnet build Demo.Api --no-restore
dotnet run --project Demo.Api
```

Rechargement pendant le développement :

```shell
dotnet watch --project Demo.Api run
```

---

## .NET : gérer une solution

Créer une solution et y ajouter le projet précédent :

```shell
dotnet new sln -n Demo --format slnx
dotnet sln Demo.slnx add Demo.Api/Demo.Api.csproj
dotnet sln Demo.slnx list
```

Migrer une ancienne solution `.sln` vers `.slnx` :

```shell
dotnet sln Demo.sln migrate
```

La migration crée `Demo.slnx` sans supprimer `Demo.sln`.

---

## .NET : tester et publier

Créer un projet xUnit et référencer l'API :

```shell
dotnet new xunit -n Demo.Tests
dotnet add Demo.Tests reference Demo.Api
dotnet test Demo.Tests
dotnet test Demo.Tests --filter "FullyQualifiedName~UserTests"
```

Publication Release et dépendances obsolètes :

```shell
dotnet publish Demo.Api -c Release -o artifacts/api
dotnet list Demo.Api package --outdated
```

Le filtre suppose que des tests `UserTests` ont été ajoutés.

---

## .NET : fonction à tester en C#

Dans `Demo.Api/Calculatrice.cs`, ajouter la fonction à tester :

```csharp
namespace Demo.Api;

public static class Calculatrice
{
    public static int Additionner(int a, int b) => a + b;
}
```

---

## .NET : un test xUnit en C#

Dans `Demo.Tests/CalculatriceTests.cs`, ajouter le test :

```csharp
using Demo.Api;
using Xunit;

public class CalculatriceTests
{
    [Fact]
    public void Additionner_DeuxNombres_RetourneLaSomme()
    {
        Assert.Equal(5, Calculatrice.Additionner(2, 3));
    }
}
```

`[Fact]` désigne un test ; `Assert.Equal` compare le résultat attendu au résultat obtenu.
Exécuter le test avec `dotnet test Demo.Tests`.

---

## .NET : mettre à jour

Comparer les SDK et runtimes installés aux dernières versions publiées :

```shell
dotnet --list-sdks
dotnet sdk check
```

Sous Windows, mettre à jour .NET 10 ou installer .NET 11 :

```shell
winget upgrade --id Microsoft.DotNet.SDK.10 --source winget
winget install --id Microsoft.DotNet.SDK.11 --source winget
```

Sous macOS/Linux, utiliser l'installateur ou le gestionnaire de paquets d'origine.
Pour changer de version majeure, modifier `<TargetFramework>` (par exemple `net11.0`)
et `global.json` s'il existe, puis lancer `dotnet build` et `dotnet test`.

## Infrastructure as Code: AWS ja Terraform

Tiedostot:
|   appi.png
|   main.tf
|   outputs.tf
|   README.md
|   terraform.png
|   terraform.tfvars
|   variables.tf
\---app
        app.py
        Dockerfile
        requirements.txt

Tiedostojen tehtävät:
- main.tf
    AWS:n määrittely ja EC2 käynnistys
- variables.tf
    Terraformin muuttujien määrittely
- terraform.tfvars
    Muuttujien paikalliset arvot
- outputs.tf
    Terraformin planin jälkeiset tulosteet
- app/app.py
    Verkkosovellus
- Dockerfile
    Docker-kuvan rakentaminen
- requirements.txt
    Verkkosovelluken (python) riippuvuudet

### Docker-kuva

- Python:3.12-slim
- Flask 3.1.1

Terraformin main.tf user_data "asennuksen automatisointi" kohdassa
1. Asennetaan docker debianille
2. Siirretään /app kansion sisältö instanssille
3. Luodaan docker kuva "dockerfile" määritysten mukaisesti
4. Käynnistetään flask-sovellus docker-kontissa

### Pohdinta

- Mitä hyötyjä Infrastructure as Code tuo verrattuna käsin tehtäviin asennuksiin?
    - Resurssien automatisointi (palvelimet, verkot jne) voidaan luoda automaattisesti
    - Helppous/nopeus/toistettavuus
        --> Muutamalla komennolla verkkosaitti ylös
        --> Jolloin myyntimielessä, helppo nostaa verkkosivusto/sovellus/vast. myynnin jälkeen ylös
- Mitkä osat ympäristöstä automatisoitiin?
    - EC2-instanssi (dabian)
    - VPC ja sen julkinen aliverkko
    - Ulkoverkon yhteys (internet gateway)
    - Security group (palomuuri)
    - Dockerin asennus (apt)
    - Tulostiedostot (outputs.tf)
- Mitä tapahtuu Terraform State -tiedostossa?
    - Tiedosto sisältää terraformilla ajetun sovellusympäristön tiedot
    - Tiedosto päivittyy sitä mukaan mitä terraformilla tehdään (apply/plan/destroy)
- Millaisia riskejä liittyy Terraform State -tiedoston hallintaan?
    - Tietoturva --> ei pidä julkaista missään julkisissa palveluissa
    - Jos tiedosto häviää/vioittuu, ei terraform tiedä mitä sillä on hallinnoitu
- Miten tämä harjoitus liittyy DevOps- ja CI/CD-ajatteluun?
    - Yhdistettiin sovelluskehitystä infran luontiin
        --> terraformilla AWS infra pystyyn
        --> dockerilla sovellus pystyyn
    - "Infrastructure as Code"
        --> Palvelimen tiedot, verkot, aliverkot, palomuurisäännöt jne. määriteltiin koodina
    - CI/CD tarkoitettanee automaatiota tässä projektissa?

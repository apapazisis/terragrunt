# terragrunt
Working with terragrunt

Υποδομή AWS (VPC + Lambda) με Terragrunt και δικά μας Terraform modules
(χωρίς εξωτερικά modules).

## Δομή

```
root.hcl                        # remote state (S3) + AWS provider, κοινά για όλα
modules/                        # Terraform modules (resources)
  vpc/                          #   VPC, subnets, IGW, NAT, route tables
  lambda/                       #   γενικό: function, IAM role, log group, security group
src/
  hello/handler.py              # κώδικας της Lambda "hello"
_envcommon/                     # κλήσεις των modules, κοινές για όλα τα environments
  vpc.hcl
  lambda-hello.hcl              #   modules/lambda + src/hello, μέσα στο VPC (dependency)
environments/
  dev/                          # το ίδιο για stage/ και prod/
    env.hcl                     # environment, account ID, VPC CIDR, NAT
    eu-central-1/
      region.hcl                # region + availability zones
      vpc/terragrunt.hcl        # unit: VPC
      lambda-hello/terragrunt.hcl  # unit: Lambda (τρέχει μετά το VPC)
```

## Environments

| Environment | VPC CIDR       | NAT gateways          |
|-------------|----------------|-----------------------|
| dev         | `10.10.0.0/16` | 1 (για όλες τις AZs)  |
| stage       | `10.20.0.0/16` | 1 (για όλες τις AZs)  |
| prod        | `10.30.0.0/16` | 3 (ένας ανά AZ)       |

Τα CIDR δεν επικαλύπτονται, ώστε τα VPC να μπορούν να συνδεθούν μεταξύ τους
(peering / Transit Gateway) αργότερα.

## Χρήση

1. Βάλε τα AWS account IDs στα `environments/<env>/env.hcl` (τώρα είναι placeholders).
   Αν όλα τα environments είναι στο ίδιο account, βάλε το ίδιο ID παντού.
2. Βεβαιώσου ότι έχεις AWS credentials για το account του environment
   (π.χ. `export AWS_PROFILE=...`).
3. Τρέξε:

```bash
cd environments/dev/eu-central-1/vpc
terragrunt plan
terragrunt apply
```

ή για όλα τα units ενός environment:

```bash
cd environments/dev
terragrunt run --all plan
```

Στο πρώτο run το Terragrunt προτείνει να δημιουργήσει το S3 bucket για το state
(`terragrunt-tfstate-<account_id>-<region>`).

## Νέο environment ή region

- Environment: αντέγραψε π.χ. το `environments/stage` σε `environments/qa` και άλλαξε το `env.hcl`
  (όνομα, account ID, νέο CIDR που δεν επικαλύπτεται).
- Region: αντέγραψε το `environments/<env>/eu-central-1` σε π.χ. `environments/<env>/eu-west-1` και
  άλλαξε το `region.hcl`. Πρόσεξε ότι το CIDR έρχεται από το `env.hcl`, οπότε για
  δεύτερο region στο ίδιο environment βάλε override του `cidr` στο unit.

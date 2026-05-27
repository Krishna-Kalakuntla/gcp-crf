terraform {
    required_version = ">= 1.5"
    required_providers{
        google = {source = "hashicorp/google", version = ">= 7.4, < 8.0" }
        archive = {source = "hashicorp/archive", version = "~> 2.4"}
        random = {source = "hashicorp/random", version = "~> 3.6"}
    }
}

provider "google" {
    project = "playground-s-11-8f0a4054"
    region = "us-central1"
}

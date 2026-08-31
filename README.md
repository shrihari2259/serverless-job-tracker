<div align="center">
  <img src="https://readme-typing-svg.herokuapp.com?font=Fira+Code&weight=600&size=35&pause=1000&color=FF9900&center=true&vCenter=true&width=800&lines=Serverless+AWS+Job+Tracker;Automated+Pipeline+via+Terraform;Zero+Manual+Data+Entry" alt="Typing SVG" />
</div>

<p align="center">
  <a href="#-architecture"><img src="https://img.shields.io/badge/Architecture-View-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white" alt="Architecture" /></a>
  <a href="#-tech-stack"><img src="https://img.shields.io/badge/Tech_Stack-Explore-844FBA?style=for-the-badge&logo=terraform&logoColor=white" alt="Tech Stack" /></a>
  <a href="#-infrastructure-as-code"><img src="https://img.shields.io/badge/Deployment-Terraform-3776AB?style=for-the-badge&logo=python&logoColor=white" alt="Deployment" /></a>
</p>

---

## 🚀 Overview

Navigating high-volume job applications across platforms like LinkedIn, Workday, and Greenhouse often leads to organizational fatigue and abandoned tracking spreadsheets. 

This project solves that by introducing a **fully automated, end-to-end serverless application**. A custom cross-platform Chrome extension acts as a universal aggregator, standardizing job metadata directly from the DOM and synchronizing it to a centralized AWS database with a single click. 

## 🛠️ Tech Stack

### Cloud Infrastructure & Compute
![AWS](https://img.shields.io/badge/Amazon_AWS-232F3E?style=for-the-badge&logo=amazon-aws&logoColor=white)
![AWS Lambda](https://img.shields.io/badge/AWS_Lambda-FF9900?style=for-the-badge&logo=aws-lambda&logoColor=white)
![API Gateway](https://img.shields.io/badge/API_Gateway-FF4F8B?style=for-the-badge&logo=amazonapigateway&logoColor=white)
![DynamoDB](https://img.shields.io/badge/DynamoDB-4053D6?style=for-the-badge&logo=amazondynamodb&logoColor=white)

### Automation & Deployment
![Terraform](https://img.shields.io/badge/Terraform-844FBA?style=for-the-badge&logo=terraform&logoColor=white)
![IAM Security](https://img.shields.io/badge/AWS_IAM-DD344C?style=for-the-badge&logo=amazoniam&logoColor=white)

### Frontend & Scripting
![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?style=for-the-badge&logo=javascript&logoColor=black)
![Python 3.12](https://img.shields.io/badge/Python_3.12-3776AB?style=for-the-badge&logo=python&logoColor=white)
![HTML5](https://img.shields.io/badge/HTML5-E34F26?style=for-the-badge&logo=html5&logoColor=white)

---

## 🏗️ Architecture Flow

1. **DOM Ingestion:** A custom JavaScript browser extension parses DOM elements (Company, Role, URL) from job boards in real-time.
2. **API Routing:** The payload hits an **Amazon API Gateway (HTTP API)** configured with strict cross-origin (CORS) rules.
3. **Serverless Compute:** An **AWS Lambda** function (Python 3.12) intercepts the POST request, generates a UUID, applies an ISO timestamp, and formats the data.
4. **NoSQL Persistence:** Data is securely written to a highly available **Amazon DynamoDB** table using a partition key for low-latency querying.
5. **Presentation Layer:** A static dashboard hosted on **Amazon S3** fetches the database records via a GET route, rendering a clean, consolidated view of all applications.

*(Insert your Architecture Diagram or UI Screenshots here)*
`<img src="path/to/your/screenshot.png" width="800" />`

---

## 🔒 Infrastructure as Code (IaC)

This entire backend is 100% codified using **Terraform**. To ensure production-grade security, the infrastructure deploys with:
* **Least-Privilege IAM Roles:** The Lambda function is restricted to explicitly allowed `dynamodb:PutItem` and `dynamodb:Scan` actions.
* **Decoupled Integrations:** API Gateway proxy integrations map directly to the Lambda ARN.
* **Automated Packaging:** Terraform dynamically archives the Python application payload (`.zip`) and triggers updates upon code changes using source code hashing.

## ⚡ Quick Start

To deploy this architecture to your own AWS account:

```bash
# 1. Clone the repository
git clone [https://github.com/yourusername/aws-serverless-job-tracker.git](https://github.com/yourusername/aws-serverless-job-tracker.git)

# 2. Initialize Terraform
cd aws-backend
terraform init

# 3. Review the infrastructure plan
terraform plan

# 4. Deploy all resources to AWS
terraform apply --auto-approve

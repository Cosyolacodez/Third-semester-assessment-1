variable "public_subnet_cidrs" {
  description = "List of public subnet CIDR blocks"
  type        = list(string)
  
  
}

variable "private_cidrs" {
  description = "List of private subnet CIDR blocks"
  type        = list(string)
  
  
}

variable "database_cidrs" {
  description = "List of database subnet CIDR blocks"
  type        = list(string)
  
  
}
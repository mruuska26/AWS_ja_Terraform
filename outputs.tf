output "instance_id" {
  description = "Luodun EC2-instanssin tunniste"
  value       = aws_instance.web.id
}
output "availability_zone" {
  description = "EC2-instanssin saatavuusalue"
  value       = aws_instance.web.availability_zone
}
output "instance_state" {
  description = "EC2-instanssin tila"
  value       = aws_instance.web.instance_state
}
output "ami_id" {
  description = "EC2-instanssin käyttämän Debian AMI:n tunniste"
  value       = aws_instance.web.ami
}
output "vpc_id" {
  description = "Luodun VPC-verkon tunniste"
  value       = aws_vpc.main.id
}
output "instance_ip" {
  description = "EC2-instanssin yksityinen IP-osoite"
  value       = aws_instance.web.private_ip
}
output "public_ip" {
  description = "EC2-instanssin julkinen IP-osoite"
  value       = aws_instance.web.public_ip
}
output "app_url" {
  description = "Verkkosovelluksen osoite"
  value       = "http://${aws_instance.web.public_ip}:${var.app_port}"
}
data "archive_file" "function" {
  type        = "zip"
  source_dir  = "${path.module}/../functions/headline"
  output_path = "${path.module}/build/headline.zip"
}

resource "yandex_function" "headline" {
  name              = "sitewomen-headline"
  description       = "Возвращает строку, которую главная страница показывает посетителю"
  runtime           = "python312"
  entrypoint        = "index.handler"
  memory            = 128
  execution_timeout = 10
  user_hash         = filesha256("${path.module}/../functions/headline/index.py")

  content {
    zip_filename = data.archive_file.function.output_path
  }
}

resource "yandex_function_iam_binding" "public" {
  function_id = yandex_function.headline.id
  role        = "functions.functionInvoker"
  members     = ["system:allUsers"]
}
